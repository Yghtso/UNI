<?php
    try {
        $connection_string = "mysql:host=localhost;dbname=Lab13";
        $user = "user";
        $password = "password";

        $pdo = new PDO($connection_string, $user, $password);

        $sql = "SELECT * FROM USERS";
        $result = $pdo->query($sql);

        while ($row = $result->fetch()) {
            
        }

        $pdo = null;

    } catch (Throwable $error) {
        die($error->getMessage());
    }
?>