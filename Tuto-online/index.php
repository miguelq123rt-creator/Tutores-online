<?php
/*
    ARCHIVO: index.php
    PROYECTO: TutoresOn-Line
    DESCRIPCIÓN: Página principal de la plataforma.

    NOTA: Por ahora no usamos base de datos.
    Más adelante aquí se conectará MySQL (phpMyAdmin).
*/

// Nombre del sitio. Si algún día cambia, solo se modifica aquí.
$nombre_sitio = "TutoresOn-Line";
$ruta_base = "";
$ruta_secciones = "";
?>
<!DOCTYPE html>
<html lang="es">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo $nombre_sitio; ?> | Encuentra tu tutor</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Manrope:wght@400;500;600;700;800&family=Poppins:wght@400;500;600;700;800&display=swap" rel="stylesheet">

    <!-- Hoja de estilos del proyecto -->
    <link rel="stylesheet" href="css/style.css">
</head>

<body>

    <?php require_once __DIR__ . "/includes/header.php"; ?>


    <main>

        <!-- Sección principal -->
        <section class="principal" id="inicio">
            <div class="contenedor principal-contenido">
                <div class="principal-texto-contenedor">
                    <h1>Aprende con un tutor que se ajuste a lo que necesitas</h1>
                    <p class="principal-texto">
                        En <?php echo $nombre_sitio; ?> conectamos estudiantes con tutores de distintas materias.
                        Elige entre clases virtuales o presenciales y reserva tu sesión.
                    </p>
                </div>

                <div class="principal-imagen-contenedor">
                    <img src="img/profesor.png" alt="Profesor dando una clase en línea" class="principal-imagen">
                </div>
            </div>
        </section>


        <!-- Buscador de tutores -->
        <section class="buscador" id="buscador">
            <div class="contenedor">

                <!-- Por ahora el formulario no busca nada; solo es la parte visual -->
                <!--
                    JS (futuro) - FORMULARIO DEL BUSCADOR
                    Qué hará: revisar que el campo no esté vacío antes de enviar el formulario.
                    Cómo conectarlo: agregar un id a la etiqueta <form>
                    (sugerido: id="formulario-buscador") y usar el evento "submit".
                -->
                <form class="buscador-formulario" action="index.php" method="get">
                    <label for="materia">¿Qué materia necesitas?</label>

                    <div class="buscador-campos">
                        <input
                            type="text"
                            id="materia"
                            name="materia"
                            placeholder="Ejemplo: Matemáticas, Inglés, Programación"
                        >
                        <button type="submit">Buscar tutor</button>
                    </div>
                </form>

            </div>
        </section>


        <!-- Tutores destacados -->
        <section class="tutores" id="tutores">
            <div class="contenedor">

                <h2>Tutores destacados</h2>
                <p class="seccion-subtitulo">Algunos de los tutores que puedes encontrar en la plataforma.</p>

                <!--
                    JS (futuro) - LISTA DE TUTORES
                    Qué hará: mostrar u ocultar las tarjetas según la materia buscada.
                    Cómo conectarlo: agregar un id a este <div>
                    (sugerido: id="lista-tutores") y trabajar con las tarjetas que tenga dentro.
                -->
                <div class="tutores-lista">

                    <!--
                        Aquí irán las tarjetas de los tutores.
                        Más adelante se mostrarán desde la base de datos.
                    -->

                </div>

            </div>
        </section>


        <!-- Cómo funciona -->
        <section class="como-funciona" id="como-funciona">
            <div class="contenedor">

                <h2>Cómo funciona</h2>

                <!--
                    JS (futuro) - PASOS DE "CÓMO FUNCIONA" (opcional)
                    Qué hará: resaltar cada paso al pasar el mouse (efecto visual).
                    Cómo conectarlo: usar la clase "paso" que ya tiene cada paso,
                    o agregar un id a este <div> (sugerido: id="lista-pasos").
                -->
                <div class="pasos-lista">

                    <div class="paso">
                        <span class="paso-numero">1</span>
                        <h3>Busca</h3>
                        <p>Escribe la materia que necesitas y mira los tutores disponibles.</p>
                    </div>

                    <div class="paso">
                        <span class="paso-numero">2</span>
                        <h3>Elige</h3>
                        <p>Revisa la información del tutor y si da clases virtuales o presenciales.</p>
                    </div>

                    <div class="paso">
                        <span class="paso-numero">3</span>
                        <h3>Reserva</h3>
                        <p>Solicita tu sesión en el horario que el tutor tenga disponible.</p>
                    </div>

                </div>

            </div>
        </section>

    </main>


    <?php require_once __DIR__ . "/includes/footer.php"; ?>

    <!--
        JS (futuro) - AQUÍ SE CONECTA EL SCRIPT
        Cuando crees tu archivo de JavaScript, se enlaza justo aquí,
        antes de cerrar el body, para que la página ya esté cargada
        cuando el código busque los elementos.
        Ejemplo: <script src="js/script.js"></script>
    -->

</body>

</html>