package backstage;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Classe responsável por abrir a conexão com o banco de dados.
 * Todas as outras classes chamam Conexao.conectar(), sem repetir
 * a URL, o usuário e a senha.
 */
public class Conexao {

    // Endereço do banco, no formato jdbc:postgresql://servidor:porta/banco
    // localhost = este computador. A porta do nosso PostgreSQL é 5433
    // (a padrão seria 5432). O banco se chama backstage.
    private static final String URL = "jdbc:postgresql://localhost:5433/backstage";

    // Login do PostgreSQL. Troque SUA_SENHA_AQUI pela senha real.
    private static final String USUARIO = "postgres";
    private static final String SENHA = "SUA_SENHA_AQUI";

    // Abre a conexão e devolve o objeto Connection.
    // Se a senha estiver errada ou o banco desligado, lança SQLException.
    public static Connection conectar() throws SQLException {
        return DriverManager.getConnection(URL, USUARIO, SENHA);
    }
}
