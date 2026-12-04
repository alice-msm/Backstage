package backstage;

import java.sql.Connection;
import java.sql.SQLException;

/**
 * Testa se o Java consegue se conectar ao banco.
 * Resultado esperado: "Conectado ao banco: backstage".
 */
public class TesteConexao {

    public static void main(String[] args) {
        // try (...) com o recurso entre parênteses fecha a conexão
        // sozinho ao terminar o bloco, mesmo se der erro.
        try (Connection con = Conexao.conectar()) {
            // getCatalog() devolve o nome do banco conectado.
            System.out.println("Conectado ao banco: " + con.getCatalog());
        } catch (SQLException e) {
            // Se algo falhar (senha, porta, banco desligado), mostra a
            // mensagem em vez de o programa quebrar.
            System.out.println("Erro de conexao: " + e.getMessage());
        }
    }
}
