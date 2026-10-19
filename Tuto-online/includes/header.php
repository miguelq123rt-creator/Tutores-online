<!-- Encabezado -->
<header class="encabezado">
    <div class="contenedor encabezado-contenido">

        <!-- Logotipo (se escribe con PHP usando la variable de arriba) -->
        <a href="<?php echo $ruta_base; ?>index.php" class="logotipo"><?php echo $nombre_sitio; ?></a>

        <!-- Menú de navegación: cada enlace lleva a una sección de esta página -->
        <!--
            JS (futuro) - MENÚ DE NAVEGACIÓN
            Qué hará: resaltar el enlace de la sección que el usuario está viendo.
            Cómo conectarlo: agregar un id a la etiqueta <nav>
            (sugerido: id="menu-navegacion") y recorrer sus enlaces <a> con JavaScript.
        -->
        <nav class="menu">
            <a href="<?php echo $ruta_secciones; ?>#inicio">Inicio</a>
            <a href="<?php echo $ruta_secciones; ?>#tutores">Tutores</a>
            <a href="<?php echo $ruta_secciones; ?>#como-funciona">Cómo funciona</a>
            <a href="<?php echo $ruta_secciones; ?>#contacto">Contacto</a>
        </nav>

        <!-- Inicio de sesión y registro (esquina superior derecha) -->
        <!--
            PHP / JS (futuro) - INICIO DE SESIÓN Y REGISTRO
            Por ahora los enlaces tienen href="#" y no llevan a ninguna parte.
            Qué harán: llevar a las páginas de inicio de sesión y de registro.
            Cómo conectarlos: cambiar el href="#" por la página que crees
            (por ejemplo, la de inicio de sesión y la de registro) y, con PHP,
            mostrar el nombre del usuario en lugar de estos enlaces cuando ya haya iniciado sesión.
            Para JavaScript, se pueden usar las clases "boton-sesion" y "boton-registro".
        -->
        <div class="acceso">
            <a href="<?php echo $ruta_base; ?>usuarios/login.php" class="boton-sesion">Iniciar sesión</a>
            <a href="<?php echo $ruta_base; ?>usuarios/registro.php" class="boton-registro">Registrarse</a>
        </div>

    </div>
</header>
