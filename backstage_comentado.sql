-- =====================================================================
-- BackStage - Sistema de gerenciamento de produtora de eventos e shows
-- Banco de dados: PostgreSQL
--
-- Este script cria o banco inteiro: tabelas, view, function, procedure,
-- dados de exemplo e consultas. Rode no pgAdmin (Query Tool) conectado
-- ao banco "backstage", apertando F5 sem selecionar nada.
-- =====================================================================


-- =====================================================================
-- PARTE 1: DDL (Data Definition Language) - criação das tabelas
--
-- A ordem importa: uma chave estrangeira (FK) só pode apontar para uma
-- tabela que já existe. Por isso criamos primeiro as tabelas sem FK,
-- depois as que têm FK e por último as tabelas associativas.
--
-- Constraints usadas:
--   PRIMARY KEY  identifica cada linha, único e nunca vazio
--   FOREIGN KEY  liga uma tabela a outra (integridade referencial)
--   NOT NULL     a coluna é obrigatória
--   UNIQUE       o valor não pode se repetir
--   CHECK        regra de negócio sobre o conteúdo da coluna
--   DEFAULT      valor padrão quando nada é informado
-- =====================================================================

-- ---------------------------------------------------------------------
-- Tabelas SEM chave estrangeira (lado "1" de todas as suas ligações)
-- ---------------------------------------------------------------------

-- Produtora: a empresa que organiza os eventos.
-- SERIAL gera o número do id sozinho (1, 2, 3...), então nunca
-- informamos o id num INSERT.
-- CHAR(14) guarda o CNPJ só com números (14 dígitos).
-- O UNIQUE no cnpj impede cadastrar a mesma empresa duas vezes.
CREATE TABLE Produtora (
    id_produtora  SERIAL,
    nome_fantasia VARCHAR(100) NOT NULL,
    cnpj          CHAR(14)     NOT NULL,
    telefone      VARCHAR(20),
    email         VARCHAR(100),
    endereco      VARCHAR(150),
    CONSTRAINT pk_produtora PRIMARY KEY (id_produtora),
    CONSTRAINT uq_produtora_cnpj UNIQUE (cnpj)
);

-- Local: espaço onde um evento acontece.
-- CHAR(2) guarda a sigla do estado (BA, SP...).
-- O CHECK recusa capacidade zero ou negativa.
CREATE TABLE Local (
    id_local   SERIAL,
    nome       VARCHAR(100),
    endereco   VARCHAR(150),
    cidade     VARCHAR(100) NOT NULL,
    capacidade INTEGER      NOT NULL,
    estado     CHAR(2)      NOT NULL,
    CONSTRAINT pk_local PRIMARY KEY (id_local),
    CONSTRAINT ck_local_capacidade CHECK (capacidade > 0)
);

-- Artista: quem se apresenta nos shows.
-- Não tem UNIQUE no nome porque dois artistas podem ter o mesmo nome
-- artístico.
CREATE TABLE Artista (
    id_artista       SERIAL,
    nome_artistico   VARCHAR(100),
    genero_musical   VARCHAR(50),
    telefone_contato VARCHAR(20),
    email            VARCHAR(100),
    CONSTRAINT pk_artista PRIMARY KEY (id_artista)
);

-- Patrocinador: empresa que apoia um ou mais eventos.
CREATE TABLE Patrocinador (
    id_patrocinador SERIAL,
    cnpj            CHAR(14),
    telefone        VARCHAR(20),
    responsavel     VARCHAR(100),
    ramo_atividade  VARCHAR(80),
    nome_empresa    VARCHAR(100) NOT NULL,
    CONSTRAINT pk_patrocinador PRIMARY KEY (id_patrocinador),
    CONSTRAINT uq_patrocinador_cnpj UNIQUE (cnpj)
);

-- ---------------------------------------------------------------------
-- Tabelas COM chave estrangeira (lado "N" das relações 1:N)
-- ---------------------------------------------------------------------

-- Evento: cada evento é organizado por UMA produtora.
-- DATE guarda só a data (sem hora).
-- A FK id_produtora garante que o evento aponte para uma produtora
-- que existe. É NOT NULL porque todo evento tem exatamente uma produtora.
-- O CHECK ck_evento_datas impede que o evento termine antes de começar.
CREATE TABLE Evento (
    id_evento           SERIAL,
    nome                VARCHAR(100) NOT NULL,
    data_inicio         DATE         NOT NULL,
    data_fim            DATE         NOT NULL,
    descricao           VARCHAR(255),
    capacidade_prevista INTEGER,
    id_produtora        INTEGER      NOT NULL,
    CONSTRAINT pk_evento PRIMARY KEY (id_evento),
    CONSTRAINT fk_evento_produtora FOREIGN KEY (id_produtora)
        REFERENCES Produtora (id_produtora),
    CONSTRAINT ck_evento_datas CHECK (data_fim >= data_inicio),
    CONSTRAINT ck_evento_capacidade CHECK (capacidade_prevista IS NULL OR capacidade_prevista > 0)
);

-- Show: cada show pertence a UM evento.
-- TIMESTAMP guarda data e hora juntas.
-- duracao é em minutos.
-- DEFAULT 'AGENDADO': se o status não for informado, o show nasce agendado.
-- O CHECK de status só aceita três valores.
CREATE TABLE Show (
    id_show   SERIAL,
    nome      VARCHAR(100) NOT NULL,
    data_hora TIMESTAMP    NOT NULL,
    duracao   INTEGER      NOT NULL,
    status    VARCHAR(20)  NOT NULL DEFAULT 'AGENDADO',
    id_evento INTEGER      NOT NULL,
    CONSTRAINT pk_show PRIMARY KEY (id_show),
    CONSTRAINT fk_show_evento FOREIGN KEY (id_evento)
        REFERENCES Evento (id_evento),
    CONSTRAINT ck_show_duracao CHECK (duracao > 0),
    CONSTRAINT ck_show_status CHECK (status IN ('AGENDADO', 'REALIZADO', 'CANCELADO'))
);

-- Ingresso: cada ingresso pertence a UM evento.
-- NUMERIC(10,2) guarda dinheiro: até 10 dígitos, 2 depois da vírgula.
-- O UNIQUE em codigo_unico impede dois ingressos com o mesmo código
-- (ninguém consegue entrar duas vezes com o mesmo ingresso).
-- O preço pode ser 0 (cortesia), por isso o CHECK é >= 0.
CREATE TABLE Ingresso (
    id_ingresso  SERIAL,
    preco        NUMERIC(10,2) NOT NULL,
    lote         INTEGER       NOT NULL DEFAULT 1,
    data_emissao DATE          NOT NULL,
    codigo_unico VARCHAR(40)   NOT NULL,
    id_evento    INTEGER       NOT NULL,
    CONSTRAINT pk_ingresso PRIMARY KEY (id_ingresso),
    CONSTRAINT fk_ingresso_evento FOREIGN KEY (id_evento)
        REFERENCES Evento (id_evento),
    CONSTRAINT uq_ingresso_codigo UNIQUE (codigo_unico),
    CONSTRAINT ck_ingresso_preco CHECK (preco >= 0),
    CONSTRAINT ck_ingresso_lote CHECK (lote > 0)
);

-- Contrato: firmado por uma produtora com um artista para um show.
-- Tem TRÊS chaves estrangeiras, todas obrigatórias: todo contrato tem
-- exatamente uma produtora, um artista e um show.
-- O valor precisa ser maior que zero, e a vigência não pode terminar
-- antes de começar.
CREATE TABLE Contrato (
    id_contrato     SERIAL,
    data_assinatura DATE          NOT NULL,
    valor           NUMERIC(12,2) NOT NULL,
    data_inicio     DATE          NOT NULL,
    data_fim        DATE          NOT NULL,
    id_produtora    INTEGER       NOT NULL,
    id_artista      INTEGER       NOT NULL,
    id_show         INTEGER       NOT NULL,
    CONSTRAINT pk_contrato PRIMARY KEY (id_contrato),
    CONSTRAINT fk_contrato_produtora FOREIGN KEY (id_produtora)
        REFERENCES Produtora (id_produtora),
    CONSTRAINT fk_contrato_artista FOREIGN KEY (id_artista)
        REFERENCES Artista (id_artista),
    CONSTRAINT fk_contrato_show FOREIGN KEY (id_show)
        REFERENCES Show (id_show),
    CONSTRAINT ck_contrato_valor CHECK (valor > 0),
    CONSTRAINT ck_contrato_datas CHECK (data_fim >= data_inicio)
);

-- ---------------------------------------------------------------------
-- Tabelas ASSOCIATIVAS (resolvem os 3 relacionamentos N:N)
--
-- Um N:N não cabe numa chave estrangeira só. A tabela do meio tem duas
-- colunas que são, ao mesmo tempo, PK e FK. A PK composta impede repetir
-- o mesmo par.
-- ON DELETE CASCADE: se o registro de origem for apagado, os vínculos
-- dele nesta tabela são apagados junto, sem deixar linha órfã.
-- ---------------------------------------------------------------------

-- Evento_Local: um evento pode ocorrer em vários locais e um local recebe
-- vários eventos. A linha (1, 3) significa: o evento 1 ocorre no local 3.
CREATE TABLE Evento_Local (
    id_evento INTEGER NOT NULL,
    id_local  INTEGER NOT NULL,
    CONSTRAINT pk_evento_local PRIMARY KEY (id_evento, id_local),
    CONSTRAINT fk_el_evento FOREIGN KEY (id_evento)
        REFERENCES Evento (id_evento) ON DELETE CASCADE,
    CONSTRAINT fk_el_local FOREIGN KEY (id_local)
        REFERENCES Local (id_local) ON DELETE CASCADE
);

-- Evento_Patrocinador: um patrocinador apoia vários eventos e um evento
-- tem vários patrocinadores.
CREATE TABLE Evento_Patrocinador (
    id_evento       INTEGER NOT NULL,
    id_patrocinador INTEGER NOT NULL,
    CONSTRAINT pk_evento_patrocinador PRIMARY KEY (id_evento, id_patrocinador),
    CONSTRAINT fk_ep_evento FOREIGN KEY (id_evento)
        REFERENCES Evento (id_evento) ON DELETE CASCADE,
    CONSTRAINT fk_ep_patrocinador FOREIGN KEY (id_patrocinador)
        REFERENCES Patrocinador (id_patrocinador) ON DELETE CASCADE
);

-- Artista_Show: um artista participa de vários shows e um show reúne vários
-- artistas. É a única associativa com colunas próprias: cache_individual
-- e ordem_apresentacao pertencem ao PAR artista + show (o mesmo artista
-- pode cobrar valores diferentes e se apresentar em posições diferentes
-- em shows diferentes).
CREATE TABLE Artista_Show (
    id_artista         INTEGER NOT NULL,
    id_show            INTEGER NOT NULL,
    cache_individual   NUMERIC(12,2),
    ordem_apresentacao INTEGER,
    CONSTRAINT pk_artista_show PRIMARY KEY (id_artista, id_show),
    CONSTRAINT fk_as_artista FOREIGN KEY (id_artista)
        REFERENCES Artista (id_artista) ON DELETE CASCADE,
    CONSTRAINT fk_as_show FOREIGN KEY (id_show)
        REFERENCES Show (id_show) ON DELETE CASCADE,
    CONSTRAINT ck_as_cache CHECK (cache_individual IS NULL OR cache_individual >= 0),
    CONSTRAINT ck_as_ordem CHECK (ordem_apresentacao IS NULL OR ordem_apresentacao > 0)
);


-- =====================================================================
-- PARTE 2: VIEW, FUNCTION E PROCEDURE
-- =====================================================================

-- VIEW: uma consulta salva no banco com um nome. Funciona como uma tabela
-- virtual, não guarda dados próprios: a cada consulta o banco executa o
-- SELECT por trás. Esta junta Show, Evento e Produtora, para mostrar cada
-- show com o nome do evento e da produtora sem repetir o JOIN.
-- O "AS" renomeia colunas, porque as três tabelas têm uma coluna "nome".
CREATE VIEW vw_shows_detalhados AS
SELECT s.id_show,
       s.nome          AS nome_show,
       s.data_hora,
       s.duracao,
       s.status,
       e.nome          AS nome_evento,
       p.nome_fantasia AS produtora
FROM Show s
JOIN Evento e    ON e.id_evento    = s.id_evento
JOIN Produtora p ON p.id_produtora = e.id_produtora;

-- FUNCTION: recebe valores, calcula e DEVOLVE um resultado. Por isso pode
-- ser usada dentro de um SELECT. Esta soma os cachês de todos os artistas
-- de um show.
--   p_id_show      parâmetro: o número do show
--   DECLARE        cria a variável v_total, que guarda o resultado
--   COALESCE(x,0)  troca vazio por zero (show sem artistas devolve 0)
--   RETURN         devolve o valor calculado
--   $$ ... $$      delimita o corpo do código; plpgsql é a linguagem
--                  procedural do PostgreSQL
CREATE OR REPLACE FUNCTION fn_total_cache_show(p_id_show INTEGER)
RETURNS NUMERIC AS $$
DECLARE
    v_total NUMERIC;
BEGIN
    SELECT COALESCE(SUM(cache_individual), 0)
    INTO v_total
    FROM Artista_Show
    WHERE id_show = p_id_show;

    RETURN v_total;
END;
$$ LANGUAGE plpgsql;

-- PROCEDURE: executa uma AÇÃO e não devolve valor. É chamada com CALL.
-- Esta emite um ingresso: confere se o evento existe e, se existir, insere
-- o ingresso com a data de hoje (CURRENT_DATE).
-- Se o evento não existir, o RAISE EXCEPTION interrompe tudo com uma
-- mensagem clara (a FK também recusaria, mas com mensagem técnica).
CREATE OR REPLACE PROCEDURE sp_emitir_ingresso(
    p_id_evento INTEGER,
    p_preco     NUMERIC,
    p_lote      INTEGER,
    p_codigo    VARCHAR
)
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Evento WHERE id_evento = p_id_evento) THEN
        RAISE EXCEPTION 'Evento % nao encontrado', p_id_evento;
    END IF;

    INSERT INTO Ingresso (preco, lote, data_emissao, codigo_unico, id_evento)
    VALUES (p_preco, p_lote, CURRENT_DATE, p_codigo, p_id_evento);
END;
$$ LANGUAGE plpgsql;


-- =====================================================================
-- PARTE 3: DML (Data Manipulation Language) - INSERT
--
-- Os INSERTs seguem a mesma ordem da criação das tabelas, porque as FKs
-- exigem que o registro de origem já exista: a produtora vem antes do
-- evento, e o evento antes do show.
-- O id fica de fora porque o SERIAL gera sozinho. Textos e datas levam
-- aspas simples, e datas usam o formato 'ANO-MÊS-DIA'.
-- =====================================================================

INSERT INTO Produtora (nome_fantasia, cnpj, telefone, email, endereco)
VALUES
('Bahia Shows Produções', '12345678000101', '71999990001', 'contato@bahiashows.com', 'Rua Chile, 10, Salvador'),
('Nordeste Live Eventos', '98765432000102', '71999990002', 'contato@nordestelive.com', 'Av. Tancredo Neves, 500, Salvador');

INSERT INTO Local (nome, endereco, cidade, capacidade, estado)
VALUES
('Arena Fonte Nova', 'Ladeira da Fonte das Pedras, s/n', 'Salvador', 50000, 'BA'),
('Concha Acústica', 'Av. Centenário, 2000', 'Salvador', 8000, 'BA'),
('Parque de Exposições', 'Av. Paralela, 1500', 'Lauro de Freitas', 20000, 'BA');

INSERT INTO Artista (nome_artistico, genero_musical, telefone_contato, email)
VALUES
('Luna Vega', 'Pop', '7133330001', 'luna@email.com'),
('Os Tropicais', 'Axé', '7133330002', 'tropicais@email.com'),
('DJ Marés', 'Eletrônica', '7133330003', 'djmares@email.com'),
('Rafa Sertão', 'Sertanejo', '7133330004', 'rafa@email.com');

INSERT INTO Patrocinador (cnpj, telefone, responsavel, ramo_atividade, nome_empresa)
VALUES
('11222333000144', '71988880001', 'Carlos Mendes', 'Bebidas', 'Refrescos do Norte'),
('55666777000188', '71988880002', 'Ana Souza', 'Tecnologia', 'ConectaTech');

-- O último número de cada linha é a FK id_produtora.
INSERT INTO Evento (nome, data_inicio, data_fim, descricao, capacidade_prevista, id_produtora)
VALUES
('Festival Verão Salvador', '2026-12-18', '2026-12-20', 'Festival de música com três dias de shows', 30000, 1),
('Noite do Axé', '2027-01-15', '2027-01-15', 'Show de axé em noite única', 8000, 2);

-- O último número de cada linha é a FK id_evento. Os três primeiros shows
-- são do evento 1 e o quarto é do evento 2 (relação 1:N).
INSERT INTO Show (nome, data_hora, duracao, status, id_evento)
VALUES
('Abertura Pop', '2026-12-18 21:00:00', 90, 'AGENDADO', 1),
('Noite Tropical', '2026-12-19 22:00:00', 120, 'AGENDADO', 1),
('Encerramento Eletrônico', '2026-12-20 23:00:00', 150, 'CANCELADO', 1),
('Axé na Praça', '2027-01-15 20:00:00', 180, 'AGENDADO', 2);

-- Preço leva ponto decimal e não leva aspas.
INSERT INTO Ingresso (preco, lote, data_emissao, codigo_unico, id_evento)
VALUES
(150.00, 1, '2026-11-01', 'FVS-0001', 1),
(150.00, 1, '2026-11-01', 'FVS-0002', 1),
(200.00, 2, '2026-11-20', 'FVS-0003', 1),
(80.50,  1, '2026-11-10', 'NAX-0001', 2),
(80.50,  1, '2026-11-10', 'NAX-0002', 2);

-- Os três últimos números são as FKs: id_produtora, id_artista, id_show.
-- O show 4 tem dois contratos (dois artistas). O artista 4 (Rafa Sertão)
-- fica sem contrato de propósito.
INSERT INTO Contrato (data_assinatura, valor, data_inicio, data_fim, id_produtora, id_artista, id_show)
VALUES
('2026-10-01', 25000.00, '2026-12-18', '2026-12-18', 1, 1, 1),
('2026-10-01', 40000.00, '2026-12-19', '2026-12-19', 1, 2, 2),
('2026-10-05', 30000.00, '2026-12-20', '2026-12-20', 1, 3, 3),
('2026-11-02', 35000.00, '2027-01-15', '2027-01-15', 2, 2, 4),
('2026-11-02', 28000.00, '2027-01-15', '2027-01-15', 2, 1, 4);

-- Tabelas associativas: cada linha é um par (id, id).
-- O evento 1 aparece em dois locais (festival em dois espaços).
INSERT INTO Evento_Local (id_evento, id_local)
VALUES
(1, 1),
(1, 3),
(2, 2);

-- O patrocinador 1 apoia os dois eventos, e o evento 1 tem dois patrocinadores.
INSERT INTO Evento_Patrocinador (id_evento, id_patrocinador)
VALUES
(1, 1),
(1, 2),
(2, 1);

-- cache_individual e ordem_apresentacao são colunas próprias do par.
-- No show 4, Os Tropicais abrem (ordem 1) e a Luna Vega vem depois (ordem 2).
INSERT INTO Artista_Show (id_artista, id_show, cache_individual, ordem_apresentacao)
VALUES
(1, 1, 25000.00, 1),
(2, 2, 40000.00, 1),
(3, 3, 30000.00, 1),
(2, 4, 35000.00, 1),
(1, 4, 28000.00, 2);


-- =====================================================================
-- PARTE 4: DML - CONSULTAS (SELECT)
-- =====================================================================

-- 1) SELECT com WHERE: mostra só os shows agendados.
-- O WHERE filtra as LINHAS antes de qualquer agrupamento.
SELECT nome, data_hora, duracao
FROM Show
WHERE status = 'AGENDADO';

-- 2) SELECT com JOIN: lista cada contrato com o nome do artista e do show.
-- O contrato guarda só números (id_artista, id_show). O JOIN liga cada FK
-- à PK que ela referencia e traz os nomes.
-- Necessidade do sistema: ver quem foi contratado para qual show e por
-- quanto. O JOIN só traz quem tem correspondência dos dois lados, então
-- o artista sem contrato não aparece.
SELECT a.nome_artistico AS artista,
       s.nome           AS show,
       c.valor
FROM Contrato c
JOIN Artista a ON a.id_artista = c.id_artista
JOIN Show s    ON s.id_show    = c.id_show;

-- 3) GROUP BY + ORDER BY: total de contratos e valor por artista.
-- O GROUP BY agrupa as linhas por artista e o COUNT e o SUM são calculados
-- dentro de cada grupo. Toda coluna do SELECT que não é agregação precisa
-- estar no GROUP BY. O ORDER BY ... DESC ordena do maior para o menor.
-- Necessidade do sistema: saber quanto cada artista recebe em contratos.
SELECT a.nome_artistico,
       COUNT(c.id_contrato) AS total_contratos,
       SUM(c.valor)         AS valor_total
FROM Artista a
JOIN Contrato c ON c.id_artista = a.id_artista
GROUP BY a.id_artista, a.nome_artistico
ORDER BY valor_total DESC;

-- 4) HAVING: artistas com 2 ou mais contratos.
-- O HAVING filtra os GRUPOS depois do GROUP BY. Não dá para usar WHERE
-- aqui, porque o WHERE roda antes do agrupamento, quando o COUNT ainda
-- não existe.
SELECT a.nome_artistico,
       COUNT(c.id_contrato) AS total_contratos
FROM Artista a
JOIN Contrato c ON c.id_artista = a.id_artista
GROUP BY a.id_artista, a.nome_artistico
HAVING COUNT(c.id_contrato) >= 2;

-- 5) CONSULTA INTEGRADA (JOIN + WHERE + GROUP BY + HAVING + ORDER BY).
-- Necessidade do sistema: quanto cada evento gasta com contratos de shows
-- que ainda vão acontecer, mostrando só eventos acima de 60 mil.
-- Ordem de execução:
--   1. FROM e os JOIN ligam Evento, Produtora, Show e Contrato
--   2. WHERE descarta os contratos de shows cancelados (filtra linhas)
--   3. GROUP BY forma um grupo por evento
--   4. HAVING mantém só os grupos com soma maior que 60.000 (filtra grupos)
--   5. SELECT calcula o COUNT e o SUM
--   6. ORDER BY ordena pelo maior gasto
-- O Festival tem 3 contratos (95.000), mas o do show cancelado (30.000)
-- sai pelo WHERE, e sobram 65.000.
SELECT e.nome          AS evento,
       p.nome_fantasia AS produtora,
       COUNT(c.id_contrato) AS total_contratos,
       SUM(c.valor)         AS total_gasto
FROM Evento e
JOIN Produtora p ON p.id_produtora = e.id_produtora
JOIN Show s      ON s.id_evento    = e.id_evento
JOIN Contrato c  ON c.id_show      = s.id_show
WHERE s.status <> 'CANCELADO'
GROUP BY e.id_evento, e.nome, p.nome_fantasia
HAVING SUM(c.valor) > 60000
ORDER BY total_gasto DESC;


-- =====================================================================
-- PARTE 5: DML - UPDATE E DELETE
-- =====================================================================

-- UPDATE: altera linhas que já existem. O SET diz qual coluna muda e o
-- novo valor, e o WHERE diz quais linhas. Sem o WHERE, TODAS as linhas
-- seriam alteradas. As constraints continuam valendo: um status fora dos
-- três permitidos seria recusado pelo CHECK.
UPDATE Show
SET status = 'REALIZADO'
WHERE id_show = 1;

-- DELETE: remove linhas. Sem o WHERE, apagaria todos os ingressos.
-- O ingresso foi escolhido porque nenhuma outra tabela depende dele.
-- Apagar uma produtora que tem eventos seria recusado pela FK.
DELETE FROM Ingresso
WHERE codigo_unico = 'NAX-0002';


-- =====================================================================
-- PARTE 6: USO DA VIEW, DA FUNCTION E DA PROCEDURE
-- =====================================================================

-- View: consultada como uma tabela. A Abertura Pop já aparece como
-- REALIZADO, por causa do UPDATE: a view sempre mostra o estado atual.
SELECT * FROM vw_shows_detalhados;

-- Function: chamada dentro de um SELECT, uma vez para cada show.
-- O show 4 soma 63000 porque tem dois artistas (35000 + 28000).
SELECT nome, fn_total_cache_show(id_show) AS total_cache
FROM Show
ORDER BY id_show;

-- Procedure: chamada com CALL. Emite o ingresso NAX-0003 para o evento 2.
CALL sp_emitir_ingresso(2, 90.00, 1, 'NAX-0003');

-- Confere os ingressos do evento 2 (NAX-0001 e o NAX-0003 recém-emitido).
SELECT id_ingresso, codigo_unico, preco, lote, data_emissao
FROM Ingresso
WHERE id_evento = 2;
