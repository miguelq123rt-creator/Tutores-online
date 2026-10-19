
<?php

require_once __DIR__ . "/../config/sesion.php";
require_once __DIR__ . "/../config/conexion.php";

if (
    !isset($_POST["nombre"]) ||
    !isset($_POST["email"]) ||
    !isset($_POST["password"]) ||
    !isset($_POST["rol"]) ||
    !is_string($_POST["nombre"]) ||
    !is_string($_POST["email"]) ||
    !is_string($_POST["password"]) ||
    !is_string($_POST["rol"])
) {
    exit("Por favor, complete todos los campos.");
}

$nombre = trim($_POST["nombre"]);
$email = trim($_POST["email"]);
$password = $_POST["password"];
$rol = $_POST["rol"];

if ($nombre === "" || $email === "" || $password === "" || $rol === "") {
    exit("Por favor, complete todos los campos.");
}

if (!in_array($rol, array("estudiante", "tutor"), true)) {
    exit("El rol seleccionado no es válido.");
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    exit("El correo electrónico no es válido.");
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT);

$sql = "INSERT INTO dbo.Usuarios (nombre, correo, contrasena, rol)
        VALUES (?, ?, ?, ?)";
$parametros = array($nombre, $email, $passwordHash, $rol);

$stmt = sqlsrv_query($conexion, $sql, $parametros);

if ($stmt === false) {
    $errores = sqlsrv_errors();
    $codigo = $errores[0]["code"] ?? 0;

    if ($codigo == 2601 || $codigo == 2627) {
        exit("Este correo ya está registrado.");
    }

    error_log(print_r($errores, true));
    exit("Error al registrar el usuario.");
}

sqlsrv_free_stmt($stmt);

session_regenerate_id(true);
$_SESSION["usuario"] = array(
    "nombre" => $nombre,
    "correo" => $email,
    "rol" => $rol
);

if ($rol === "tutor") {
    header("Location: ../tutores/panel.php");
} else {
    header("Location: ../usuarios/panel_estudiante.php");
}
exit;
?>
