package com.project.artconnect.util;

import com.project.artconnect.config.DatabaseConfig;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

/**
 * Utilitaire de connexion JDBC.
 * Charge le driver MySQL et retourne une connexion à la base artconnect.
 */
public class ConnectionManager {

    static {
        try {
            // Chargement explicite du driver MySQL (utile si pas de module-path)
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(
                    "Driver MySQL introuvable. Vérifiez que mysql-connector-j est dans le classpath.\n" + e);
        }
    }

    /**
     * Retourne une connexion JDBC vers la base artconnect.
     * Chaque appelant est responsable de fermer la connexion (try-with-resources).
     */
    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(
                DatabaseConfig.URL,
                DatabaseConfig.USER,
                DatabaseConfig.PASSWORD
        );
    }
}