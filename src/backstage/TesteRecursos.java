package backstage;

import java.math.BigDecimal;
import java.sql.SQLException;

/**
 * Testa a function e a procedure chamadas pelo Java.
 */
public class TesteRecursos {

    public static void main(String[] args) {
        RecursosDAO dao = new RecursosDAO();

        try {
            // Function: total de cachê de cada um dos 4 shows.
            // O show 4 soma 63000 porque tem dois artistas (35000 + 28000).
            System.out.println("--- Function: total de cache por show ---");
            for (int idShow = 1; idShow <= 4; idShow++) {
                System.out.println("Show " + idShow + ": R$ " + dao.totalCacheShow(idShow));
            }

            // Procedure: emite um ingresso para o evento 2.
            // O código é UNIQUE: para rodar de novo, troque NAX-0004 por outro.
            System.out.println("--- Procedure: emitir ingresso ---");
            dao.emitirIngresso(2, new BigDecimal("90.00"), 1, "NAX-0004");

            // Erro de propósito: o evento 99 não existe, então a procedure
            // dispara o RAISE EXCEPTION e o catch mostra a mensagem.
            // Prova que a regra de negócio do banco chega ao Java.
            System.out.println("--- Procedure com erro (evento inexistente) ---");
            dao.emitirIngresso(99, new BigDecimal("90.00"), 1, "ERR-0001");
        } catch (SQLException e) {
            System.out.println("Erro do banco: " + e.getMessage());
        }
    }
}
