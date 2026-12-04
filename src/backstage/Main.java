package backstage;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.Scanner;

/**
 * Classe principal do sistema Backstage.
 * Mostra um menu no console e chama os DAOs conforme a opção escolhida.
 * Não tem SQL aqui: todo o acesso ao banco fica nas classes DAO.
 */
public class Main {

    // Um Scanner só para o programa inteiro (ler do teclado).
    private static final Scanner teclado = new Scanner(System.in);

    // Os DAOs são criados uma vez e reaproveitados no menu.
    private static final ArtistaDAO artistaDAO = new ArtistaDAO();
    private static final ShowDAO showDAO = new ShowDAO();
    private static final RecursosDAO recursosDAO = new RecursosDAO();

    public static void main(String[] args) {
        int opcao = -1;

        // O menu repete até o usuário digitar 0.
        while (opcao != 0) {
            mostrarMenu();
            opcao = lerInt("Escolha uma opcao: ");

            // Cada operação fica dentro do try porque os DAOs lançam
            // SQLException. Assim, se der erro, o menu continua funcionando.
            try {
                switch (opcao) {
                    case 1:
                        testarConexao();
                        break;
                    case 2:
                        artistaDAO.listar();
                        break;
                    case 3:
                        inserirArtista();
                        break;
                    case 4:
                        atualizarGenero();
                        break;
                    case 5:
                        excluirArtista();
                        break;
                    case 6:
                        int minimo = lerInt("Minimo de contratos: ");
                        artistaDAO.contratosPorArtista(minimo);
                        break;
                    case 7:
                        showDAO.listarDetalhados();
                        break;
                    case 8:
                        String status = lerTexto("Status do show: ");
                        showDAO.listarPorStatus(status);
                        break;
                    case 9:
                        totalCache();
                        break;
                    case 10:
                        emitirIngresso();
                        break;
                    case 0:
                        System.out.println("Saindo do sistema...");
                        break;
                    default:
                        System.out.println("Opcao invalida, tente de novo.");
                }
            } catch (SQLException e) {
                // Aqui caem os erros do banco: constraint violada, id que
                // não existe, regra de negócio da procedure etc.
                System.out.println("Erro do banco: " + e.getMessage());
            }
        }

        teclado.close();
    }

    // Só imprime as opções na tela.
    private static void mostrarMenu() {
        System.out.println();
        System.out.println("===== BACKSTAGE =====");
        System.out.println("1  - Testar conexao");
        System.out.println("2  - Listar artistas");
        System.out.println("3  - Inserir artista");
        System.out.println("4  - Atualizar genero de um artista");
        System.out.println("5  - Excluir artista");
        System.out.println("6  - Contratos por artista (JOIN + GROUP BY + HAVING)");
        System.out.println("7  - Listar shows detalhados (view)");
        System.out.println("8  - Listar shows por status (view)");
        System.out.println("9  - Total de cache de um show (function)");
        System.out.println("10 - Emitir ingresso (procedure)");
        System.out.println("0  - Sair");
    }

    // Mesma ideia do TesteConexao, só que dentro do menu.
    private static void testarConexao() throws SQLException {
        try (Connection con = Conexao.conectar()) {
            System.out.println("Conectado ao banco: " + con.getCatalog());
        }
    }

    private static void inserirArtista() throws SQLException {
        String nome = lerTexto("Nome artistico: ");
        String genero = lerTexto("Genero musical: ");
        String telefone = lerTexto("Telefone de contato: ");
        String email = lerTexto("Email: ");
        artistaDAO.inserir(nome, genero, telefone, email);
    }

    private static void atualizarGenero() throws SQLException {
        int id = lerInt("Id do artista: ");
        String novoGenero = lerTexto("Novo genero: ");
        artistaDAO.atualizarGenero(id, novoGenero);
    }

    private static void excluirArtista() throws SQLException {
        int id = lerInt("Id do artista a excluir: ");
        artistaDAO.excluir(id);
    }

    private static void totalCache() throws SQLException {
        int idShow = lerInt("Id do show: ");
        BigDecimal total = recursosDAO.totalCacheShow(idShow);
        System.out.println("Total de cache do show " + idShow + ": R$ " + total);
    }

    private static void emitirIngresso() throws SQLException {
        int idEvento = lerInt("Id do evento: ");
        BigDecimal preco = lerDecimal("Preco: ");
        int lote = lerInt("Lote: ");
        String codigo = lerTexto("Codigo do ingresso (unico): ");
        recursosDAO.emitirIngresso(idEvento, preco, lote, codigo);
    }

    // ---------- métodos auxiliares para ler do teclado ----------

    // Lê uma linha de texto.
    private static String lerTexto(String mensagem) {
        System.out.print(mensagem);
        return teclado.nextLine().trim();
    }

    // Lê um número inteiro. Se o usuário digitar letra, avisa e pergunta
    // de novo, em vez de o programa quebrar com NumberFormatException.
    private static int lerInt(String mensagem) {
        while (true) {
            try {
                return Integer.parseInt(lerTexto(mensagem));
            } catch (NumberFormatException e) {
                System.out.println("Digite um numero inteiro valido.");
            }
        }
    }

    // Lê um valor com casas decimais (aceita virgula ou ponto).
    private static BigDecimal lerDecimal(String mensagem) {
        while (true) {
            try {
                String texto = lerTexto(mensagem).replace(",", ".");
                return new BigDecimal(texto);
            } catch (NumberFormatException e) {
                System.out.println("Digite um valor valido, por exemplo 90.00.");
            }
        }
    }
}
