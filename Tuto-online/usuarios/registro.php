
<?php
$nombre_sitio = "TutoresOn-Line";
$ruta_base = "../";
$ruta_secciones = "../index.php";
?>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Registro - TutoresOn-Line</title>
    <link rel="stylesheet" href="../css/style.css">
</head>
<body>

    <?php require_once __DIR__ . "/../includes/header.php"; ?>

    <div class="registro">
        <h1>Crear cuenta</h1>

        <form action="" method="POST">
            <input type="text" name="nombre"
                   placeholder="Nombre completo" required>

            <input type="email" name="correo"
                   placeholder="Correo electrónico" required>

            <input type="password" name="contrasena"
                   placeholder="Contraseña" required>

            <button type="submit" name="registrar">
                Registrarme
            </button>
        </form>
    </div>

</body>
</html>
