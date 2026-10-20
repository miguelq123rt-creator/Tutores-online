
<?php

$servidor = "localhost";

$opciones = array(
    "Database" => "tutoresonline",
    "Encrypt" => false
);

$conexion = sqlsrv_connect($servidor, $opciones);

if ($conexion === false) {
    die("Error al conectar con la base de datos.");
}
?>
