package backstage;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Chama no Java a FUNCTION e a PROCEDURE criadas no banco.
 *  - Function: devolve um valor, então é chamada dentro de um SELECT.
 *  - Procedure: executa uma ação, então é chamada com CALL.
 */
public class RecursosDAO {

    // Chama a function fn_total_cache_show e devolve o total de cachê do show.
    // BigDecimal é o tipo certo para dinheiro: não perde precisão como o double.
    public BigDecimal totalCacheShow(int idShow) throws SQLException {
        // A function é usada num SELECT, como no pgAdmin.
        String sql = "SELECT fn_total_cache_show(?) AS total";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idShow);

            // Como a function devolve valor, lemos o resultado com executeQuery.
            try (ResultSet rs = ps.executeQuery()) {
                rs.next(); // vai para a única linha do resultado
                return rs.getBigDecimal("total");
            }
        }
    }

    // Chama a procedure sp_emitir_ingresso com CALL.
    // Os quatro "?" seguem a ORDEM dos parâmetros da procedure:
    // evento, preço, lote e código.
    public void emitirIngresso(int idEvento, BigDecimal preco, int lote, String codigo) throws SQLException {
        String sql = "CALL sp_emitir_ingresso(?, ?, ?, ?)";

        try (Connection con = Conexao.conectar();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, idEvento);
            ps.setBigDecimal(2, preco); // preço é NUMERIC no banco
            ps.setInt(3, lote);
            ps.setString(4, codigo);

            // A procedure não devolve valor, então usamos execute()
            // e não há ResultSet.
            ps.execute();
            System.out.println("Ingresso " + codigo + " emitido pela procedure.");
        }
    }
}
