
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

if (mb_strlen($nombre, "UTF-8") > 100 || strlen($email) > 254) {
    exit("El nombre o el correo exceden la longitud permitida.");
}

$passwordHash = password_hash($password, PASSWORD_DEFAULT);

$sql = "SET NOCOUNT ON;
        SET XACT_ABORT ON;
        BEGIN TRY
            BEGIN TRANSACTION;

            DECLARE @rol VARCHAR(20) = ?;
            DECLARE @rol_id TINYINT = (
                SELECT id_rol FROM dbo.Roles WHERE nombre = @rol
            );
            IF @rol_id IS NULL
                THROW 50003, 'El rol solicitado no existe.', 1;

            INSERT INTO dbo.Usuarios (nombre, correo, contrasena_hash, rol, id_rol)
            VALUES (?, ?, ?, @rol, @rol_id);
            DECLARE @usuario_id INT = CONVERT(INT, SCOPE_IDENTITY());

            IF @rol = 'tutor'
                INSERT INTO dbo.Tutores (tutor_id) VALUES (@usuario_id);
            ELSE
                INSERT INTO dbo.Estudiantes (estudiante_id) VALUES (@usuario_id);

            COMMIT TRANSACTION;
            SELECT @usuario_id AS id;
        END TRY
        BEGIN CATCH
            IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
            THROW;
        END CATCH";
$parametros = array($rol, $nombre, $email, $passwordHash);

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

$filaUsuario = sqlsrv_fetch_array($stmt, SQLSRV_FETCH_ASSOC);
if ($filaUsuario === false || $filaUsuario === null) {
    error_log(print_r(sqlsrv_errors(), true));
    sqlsrv_free_stmt($stmt);
    exit("No se pudo completar el registro.");
}
sqlsrv_free_stmt($stmt);

session_regenerate_id(true);
$_SESSION["usuario"] = array(
    "id" => (int) $filaUsuario["id"],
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
