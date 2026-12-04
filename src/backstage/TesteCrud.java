package backstage;

import java.sql.SQLException;

/**
 * Executa o CRUD completo do Artista, uma operação de cada vez,
 * mostrando a lista antes e depois de cada mudança.
 */
public class TesteCrud {

    public static void main(String[] args) {
        ArtistaDAO dao = new ArtistaDAO();

        try {
            // CREATE: cria a Banda Teste (id 5). Está comentado para não
            // duplicar a banda a cada execução. Tire as // para rodar uma vez.
            // dao.inserir("Banda Teste", "Rock", "7133330005", "banda@email.com");

            System.out.println("--- Antes do update ---");
            dao.listar();                       // READ

            dao.atualizarGenero(5, "Pop Rock"); // UPDATE

            System.out.println("--- Depois do update ---");
            dao.listar();

            dao.excluir(5);                     // DELETE

            System.out.println("--- Depois do delete ---");
            dao.listar();

            // READ com JOIN, GROUP BY, HAVING e ORDER BY.
            System.out.println("--- Artistas com 2 ou mais contratos ---");
            dao.contratosPorArtista(2);
        } catch (SQLException e) {
            // Erros do banco (constraint violada, conexão etc.) caem aqui.
            System.out.println("Erro: " + e.getMessage());
        }
    }
}
