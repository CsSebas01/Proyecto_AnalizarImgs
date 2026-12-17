# PhotoTrace OSINT

Aplicación React para análisis local de imágenes y biblioteca privada opcional. El análisis se ejecuta en el navegador; la subida a Supabase ocurre solo al elegir archivos en la biblioteca. Los originales se guardan y descargan sin transformación, conservando los metadatos incluidos. No se convierte un archivo de otro formato a JPG.

El administrador dispone de la pestaña **Análisis forense**, que agrupa los campos disponibles de dispositivo, objetivo, captura, fechas, color y GPS. Los valores provienen de etiquetas embebidas y no son prueba de autenticidad. La ausencia de una etiqueta no demuestra que nunca existiera. La comparación de EXIF en JPEG examina la estructura del archivo; en otros formatos no se determina la presencia de ese bloque con esa comprobación.

La ubicación del dispositivo al subir es opcional: se solicita mediante el navegador y solo se guarda al confirmar la subida. El administrador puede consultar coordenadas, precisión, hora del dispositivo y fecha de guardado del servidor. Son datos distintos del GPS de la fotografía y no prueban la posición real. Para habilitarla, ejecuta `ubicacion.sql` una vez en SQL Editor después de `supabase.sql`. Las imágenes anteriores no adquieren ubicación retroactivamente. La geolocalización requiere HTTPS, permiso y compatibilidad del navegador.

## Desarrollo

Instala Node.js, ejecuta `npm install`, `npm run dev`, `npm test` y `npm run build`. El analizador local funciona sin configuración de nube.

## Biblioteca privada

1. Crea un proyecto Supabase nuevo y ejecuta `supabase.sql` en SQL Editor. Desactiva el registro público y crea los usuarios desde Authentication.
2. En SQL Editor asigna el administrador con `insert into public.roles_phototrace (user_id, role) values ('UUID_DEL_ADMIN', 'admin');`, sustituyendo el UUID por el que muestra Authentication. Crea el segundo usuario en Authentication y activa su acceso desde el panel del administrador. Sin activación no podrá acceder a la biblioteca.
3. Crea `.env.local` con `VITE_SUPABASE_URL` y `VITE_SUPABASE_ANON_KEY` (clave pública publishable o anon). Nunca incluyas service_role, contraseñas ni fotografías en el repositorio.
4. En Vercel importa el repositorio y configura las mismas dos variables públicas. Para habilitar el alias `Pibble1`, añade `VITE_PIBBLE1_EMAIL` con el correo de esa cuenta; se incluye en el código público del navegador y no es una credencial secreta. Vite compila el sitio estático. El almacenamiento, autenticación y políticas se ejecutan en Supabase.

El administrador puede seleccionar bibliotecas y descargar o eliminar imágenes, habilitar o deshabilitar el acceso a la biblioteca y asignar roles. La creación y eliminación de cuentas se realiza desde el panel de Supabase. Desactivar el acceso no desactiva el inicio de sesión de Supabase; bloquea las operaciones de almacenamiento. Limita la asignación del rol admin a personas de confianza.

## Limitaciones

ExifReader no garantiza extraer todos los campos propietarios de ExifTool. Las vistas previas dependen del navegador. La extracción de metadatos se ejecuta en el hilo principal; archivos complejos pueden retrasar la interfaz. El comparador y los informes son preliminares. La biblioteca lista hasta 1000 archivos por usuario. El servicio de Supabase y su plan establecen límites de almacenamiento, tamaño y tráfico.
