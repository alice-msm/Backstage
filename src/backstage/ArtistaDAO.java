package backstage;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * DAO (Data Access Object) do Artista: todo o SQL da tabela Artista
 * fica nesta classe, separado do resto do programa.
 * Implementa o CRUD completo: inserir, consultar, atualizar e excluir.
 *
 * Conceitos usados:
 *  - PreparedStatement: comando SQL com "?" no lugar dos valores.
 *    Os valores entram depois (setString, setInt). É a forma segura de
 *    montar SQL, porque evita SQL injection.
 *  - executeUpdate(): roda INSERT, UPDATE e DELETE e devolve quantas
 *    linhas foram afetadas.
 *  - executeQuery(): roda SELECT e devolve um ResultSet.
 *  - ResultSet: o resultado da consulta; while (rs.next()) percorre
 *    linha por linha.
 */
public class ArtistaDAO {

    // CREATE: insere um artista.
    // O id_artista fica de fora porque o SERIAL gera sozinho.
    public void inserir(String nome, String genero, String telefone, String email) throws SQLException {
        String sql = "INSERT INTO Artista (nome_artistico, genero_musical, telefone_contato, email) "
                   + "VALUES (?, ?, ?, ?)";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            // O número é a posição do "?" no SQL (começa em 1, não em 0).
            ps.setString(1, nome);
            ps.setString(2, genero);
            ps.setString(3, telefone);
            ps.setString(4, email);

            int linhas = ps.executeUpdate();
            System.out.println("Artista inserido. Linhas afetadas: " + linhas);
        }
    }

    // READ: lista todos os artistas (SELECT simples com ORDER BY).
    public void listar() throws SQLException {
        String sql = "SELECT id_artista, nome_artistico, genero_musical "
                   + "FROM Artista ORDER BY id_artista";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            // next() avança para a próxima linha e devolve false quando acabam.
            while (rs.next()) {
                // Cada get lê uma coluna da linha atual, pelo nome.
                int id = rs.getInt("id_artista");
                String nome = rs.getString("nome_artistico");
                String genero = rs.getString("genero_musical");
                System.out.println(id + " | " + nome + " | " + genero);
            }
        }
    }

    // READ com JOIN, GROUP BY, HAVING e ORDER BY.
    // Mostra quantos contratos e quanto em valor cada artista tem, só para
    // quem tem pelo menos "minimoContratos" contratos.
    // O valor mínimo vem de um parâmetro do Java e entra no HAVING pelo "?".
    // Cada pedaço do texto termina com espaço, senão as palavras do SQL
    // ficariam coladas ao juntar as linhas.
    public void contratosPorArtista(int minimoContratos) throws SQLException {
        String sql = "SELECT a.nome_artistico, "
                   + "COUNT(c.id_contrato) AS total_contratos, "
                   + "SUM(c.valor) AS valor_total "
                   + "FROM Artista a "
                   + "JOIN Contrato c ON c.id_artista = a.id_artista "
                   + "GROUP BY a.id_artista, a.nome_artistico "
                   + "HAVING COUNT(c.id_contrato) >= ? "
                   + "ORDER BY valor_total DESC";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            // setInt porque o valor é um número inteiro.
            ps.setInt(1, minimoContratos);

            // O ResultSet é aberto num try separado, DEPOIS de preencher o "?".
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String nome = rs.getString("nome_artistico");
                    int total = rs.getInt("total_contratos");
                    double valor = rs.getDouble("valor_total");
                    System.out.println(nome + " | " + total + " contratos | R$ " + valor);
                }
            }
        }
    }

    // UPDATE: troca o gênero musical de um artista.
    // Dois "?": o primeiro (SET) é o novo valor, o segundo (WHERE) diz qual
    // linha muda. Sem o WHERE, todos os artistas mudariam.
    public void atualizarGenero(int id, String novoGenero) throws SQLException {
        String sql = "UPDATE Artista SET genero_musical = ? WHERE id_artista = ?";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            // A posição segue a ordem dos "?" no SQL.
            ps.setString(1, novoGenero);
            ps.setInt(2, id);

            // Se devolver 0, o id não existe.
            int linhas = ps.executeUpdate();
            System.out.println("Artista atualizado. Linhas afetadas: " + linhas);
        }
    }

    // DELETE: exclui um artista pelo id.
    // Só funciona para artistas sem contrato: quem tem contrato é protegido
    // pela chave estrangeira fk_contrato_artista, e o banco recusa.
    public void excluir(int id) throws SQLException {
        String sql = "DELETE FROM Artista WHERE id_artista = ?";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, id);

            int linhas = ps.executeUpdate();
            System.out.println("Artista excluido. Linhas afetadas: " + linhas);
        }
    }
}
