<?php
require_once __DIR__ . "/../config/sesion.php";

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    http_response_code(405);
    exit("Método no permitido.");
}

if (
    !isset($_POST["email"], $_POST["password"]) ||
    !is_string($_POST["email"]) ||
    !is_string($_POST["password"])
) {
    exit("Por favor, complete todos los campos.");
}

$email = trim($_POST["email"]);
$password = $_POST["password"];

if ($email === "" || $password === "") {
    exit("Por favor, complete todos los campos.");
}

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    exit("El correo electrónico no es válido.");
}

require_once __DIR__ . "/../config/conexion.php";

$sql = "SELECT id, nombre, correo, contrasena_hash, rol
        FROM dbo.Usuarios
        WHERE correo = ?
          AND estado = 1";
$stmt = sqlsrv_query($conexion, $sql, array($email));
if ($stmt === false) {
    error_log(print_r(sqlsrv_errors(), true));
    exit("Error al iniciar sesión.");
}

$usuario = sqlsrv_fetch_array($stmt, SQLSRV_FETCH_ASSOC);
if ($usuario === false) {
    error_log(print_r(sqlsrv_errors(), true));
    sqlsrv_free_stmt($stmt);
    exit("Error al iniciar sesión.");
}
sqlsrv_free_stmt($stmt);

if (
    $usuario === null ||
    !is_string($usuario["contrasena_hash"]) ||
    !password_verify($password, $usuario["contrasena_hash"])
) {
    exit("Correo o contraseña incorrectos.");
}

$rol = is_string($usuario["rol"]) ? trim($usuario["rol"]) : "";
if (!in_array($rol, array("estudiante", "tutor"), true)) {
    error_log("El usuario autenticado tiene un rol no válido.");
    exit("La cuenta tiene un rol no válido. Contacte al administrador.");
}

session_regenerate_id(true);

$_SESSION["usuario"] = array(
    "id" => (int) $usuario["id"],
    "nombre" => $usuario["nombre"],
    "correo" => $usuario["correo"],
    "rol" => $rol
);

if ($rol === "tutor") {
    header("Location: ../tutores/panel.php");
} else {
    header("Location: ../usuarios/panel_estudiante.php");
}
exit;
?>