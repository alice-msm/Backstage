package backstage;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Consulta shows usando a VIEW vw_shows_detalhados.
 * No Java a view é consultada como se fosse uma tabela. O JOIN entre
 * Show, Evento e Produtora fica escondido dentro da view: se a regra
 * mudar, só a view é alterada, sem mexer neste código.
 */
public class ShowDAO {

    // Lista todos os shows com o nome do evento e da produtora.
    // FROM vw_shows_detalhados: o nome da view no lugar de uma tabela.
    public void listarDetalhados() throws SQLException {
        String sql = "SELECT id_show, nome_show, nome_evento, produtora, status, data_hora "
                   + "FROM vw_shows_detalhados ORDER BY id_show";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                // Os nomes das colunas são os apelidos (AS) definidos na view.
                // getTimestamp lê uma coluna de data e hora.
                System.out.println(rs.getInt("id_show") + " | "
                        + rs.getString("nome_show") + " | "
                        + rs.getString("nome_evento") + " | "
                        + rs.getString("produtora") + " | "
                        + rs.getString("status") + " | "
                        + rs.getTimestamp("data_hora"));
            }
        }
    }

    // Filtra a view por status. Mostra que a view aceita WHERE com "?",
    // como qualquer tabela.
    public void listarPorStatus(String status) throws SQLException {
        String sql = "SELECT nome_show, nome_evento, produtora "
                   + "FROM vw_shows_detalhados WHERE status = ? ORDER BY nome_show";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    System.out.println(rs.getString("nome_show") + " | "
                            + rs.getString("nome_evento") + " | "
                            + rs.getString("produtora"));
                }
            }
        }
    }
}
