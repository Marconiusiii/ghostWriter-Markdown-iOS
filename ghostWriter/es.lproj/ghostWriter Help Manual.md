# Manual de ayuda de ghostWriter

Puedes leer este manual en la Biblioteca o abrirlo con el botón Manual de ayuda de ghostWriter de Ayuda. Tu copia de la Biblioteca se puede editar, así que puedes probar aquí mismo un ejemplo de Markdown o añadir una nota.

Al elegir Atrás después de editar, selecciona Guardar para conservar los cambios, No guardar para descartarlos o Cancelar para seguir leyendo y editando. También puedes guardar mientras trabajas mediante Acciones de archivo > Guardar ahora.

## Markdown y escritura

### Primeros pasos con Markdown

Markdown te permite dar formato a un documento mientras escribes en texto sin formato. Puedes crear un encabezado o una lista con unos pocos signos de puntuación y después elegir Renderizar para leer el resultado con formato.

Pulsa Intro dos veces para empezar un párrafo nuevo. La línea vacía indica a Markdown dónde termina un párrafo y empieza el siguiente.

Para crear un encabezado, escribe una almohadilla y un espacio antes del texto, como en # Notas de la reunión. Dentro de esa sección, puedes usar ## Decisiones y ## Próximos pasos. Cada almohadilla adicional aumenta el nivel, hasta Encabezado 6.

Pon dos asteriscos a cada lado de una palabra para escribirla en negrita, o uno a cada lado para escribirla en cursiva. Para empezar una lista, escribe un guion y un espacio para las viñetas, o 1. y un espacio para los elementos numerados.

También puedes elegir el formato desde Insertar. Para consultar ejemplos que puedes copiar en el documento, abre Acciones de archivo > Referencia de Markdown.

### Crear y abrir documentos

Elige Nuevo en la Biblioteca para crear un documento en la carpeta actual. Para volver a algo que hayas escrito, selecciona su nombre en la Biblioteca.

Elige Nueva carpeta para crear una carpeta en la ubicación actual. Al crearla, puedes elegir cómo se nombrarán los documentos que crees en ella. Introduce el nombre de la carpeta y elige una opción en "Documentos nuevos".

"Usar el ajuste de la app" sigue la opción elegida en "Al iniciar un documento nuevo" en Ajustes.

"Pedir un nombre" te permite introducir un nombre cada vez que creas un documento en esta carpeta.

"Usar la fecha de hoy" asigna la fecha actual como nombre de cada documento nuevo de esta carpeta.

Puedes cambiar esta opción en cualquier momento. Abre las acciones de la carpeta y elige "Ajustes de documentos nuevos".

Para incorporar un archivo existente, abre la carpeta donde quieras guardarlo y elige Importar. Puedes seleccionar archivos Markdown, texto sin formato, Word o PowerPoint. Los archivos de Word y PowerPoint se convierten a Markdown. Si ya existe un archivo con el mismo nombre, se añade un número al nombre de la copia importada.

Si importas un solo archivo, ghostWriter lo abre en el editor. Si aparece un mensaje de importación, ciérralo para empezar a editar. Si importas varios archivos, elige en la Biblioteca el que quieras abrir.

Los archivos importados de Markdown, texto y Word pueden ocupar hasta unos 134 MB. Para documentos más grandes, divide el contenido en archivos más pequeños antes de importarlos.

En Ayuda, elige «Restaurar archivos de ayuda» y luego «Restaurar» para añadir a tu biblioteca copias nuevas de los archivos de ayuda y bienvenida en el idioma actual de la app. Si un nombre de archivo ya está en uso, se añade un número al de la copia.

### Escritura y edición

Puedes usar Insertar mientras escribes o seleccionar palabras ya escritas y darles formato. Por ejemplo, para enlazar las palabras "orden del día" a un sitio web, selecciónalas y elige Insertar > Enlace. Aparecerán como texto del enlace. Introduce la dirección web como destino.

Para organizar información en una tabla, elige Tabla en Insertar e introduce el número de columnas y filas. Cuenta la fila de encabezados como la primera fila. Para un horario con un encabezado y tres citas, introduce cuatro filas.

Abre Acciones de archivo para guardar, compartir, buscar y reemplazar texto o consultar la sintaxis de Markdown. Al abrir Acciones de archivo, se oculta el teclado. Elige Cancelar para cerrar el panel.

Si alguien te indica un número de línea para revisar, abre Acciones de archivo > Ir a la línea. Introduce el número y elige Ir para colocar el cursor en esa línea.

### Listas y sangría

Cuando Listas automáticas está activado, pulsar Intro después de una viñeta, un elemento numerado o una tarea continúa la lista. Pulsa Intro en un elemento de lista vacío para terminar la lista.

Usa Aumentar sangría y Reducir sangría encima del teclado en pantalla para cambiar el nivel de anidación de la línea actual o de las líneas seleccionadas. Elige tabulaciones, dos espacios o cuatro espacios en Ajustes > Edición.

### Esquema y vista previa con formato

Esquema muestra los encabezados que has escrito, en el orden del documento y con sus niveles. Si estás tomando notas de una reunión y quieres añadir una decisión, elige Esquema y después el encabezado Decisiones. El cursor se desplaza allí para que puedas seguir escribiendo.

Elige Renderizar para leer el documento con formato. Puedes navegar por sus encabezados, leer una tabla o seguir una nota al pie y volver a la frase de la que procede.

### HTML y CSS en tu documento

Combina HTML y Markdown en el mismo documento y elige Renderizar para ver el resultado. Puedes usar encabezados, párrafos, énfasis, enlaces, imágenes, listas, tablas, subíndices, superíndices y secciones desplegables. Para mostrar el código de un ejemplo HTML, enciérralo entre acentos graves o en un bloque de código delimitado.

Para añadir CSS, escribe un bloque style o usa el atributo style en un elemento HTML:

```html
<style>
h2 { color: navy; }
</style>

<h2>Mi encabezado</h2>
<p style="font-style: italic;">Un párrafo con estilo.</p>
```

En Acciones de archivo, elige Estilo base. Estándar aplica una hoja de estilo neutra, ghostWriter usa el tema de la app y Ninguno usa los estilos predeterminados del navegador. Tu CSS se aplica después de la hoja de estilo elegida y sigue las reglas de prioridad de CSS. Guarda tu elección y pulsa Renderizar para ver el resultado. Este será también el estilo inicial al exportar a HTML.

Los bloques de estilo no aparecen como texto ni como encabezados. El primer encabezado de nivel 1 de Markdown o h1 de HTML da título al documento. Si no hay ninguno, se usa el nombre del documento. Esquema incluye también los encabezados HTML que escribas.

Usa <details> con <summary> para crear una sección desplegable. El texto de <summary> da nombre a la sección. Al desplegarla en Renderizar, aparece el resto del contenido.

La vista renderizada no admite scripts, controladores de eventos, páginas incrustadas ni controles de formulario. Usa elementos HTML para estructurar el documento y CSS para darle formato.

### Imágenes y descripciones

Elige Insertar y, después, Imagen desde Archivos o Imagen desde la fototeca para adjuntar una imagen. Introduce un texto alternativo que describa lo que comunica la imagen, o márcala como decorativa si no aporta información.

Las imágenes se guardan junto al documento Markdown, en una carpeta con el nombre del documento seguido de -images. Si mueves o copias el documento desde la app Archivos, incluye la carpeta de imágenes para conservar los enlaces.

Las imágenes importadas de Word y PowerPoint usan enlaces de referencia de Markdown. La descripción y la referencia de cada imagen aparecen en el texto. La ubicación del archivo correspondiente se indica al final del documento.

`![Una mansión abandonada a medianoche][image-1]`

`[image-1]: Chapter-1-images/mansion.jpg`

Imagen desde la web inserta un enlace a una imagen con una dirección http:// o https://. Al renderizar, la app puede conectarse a ese sitio web para cargar la imagen, que sigue dependiendo de su disponibilidad.

Elige Gráfico táctil para un SVG, PNG o JPG preparado para una presentación táctil. Proporciona una descripción para que los lectores comprendan su propósito.

Las imágenes adjuntas pueden ocupar hasta unos 10 MB y tener hasta 40 megapíxeles cada una. Reduce las imágenes más grandes antes de insertarlas.

### Notas al pie

Una nota al pie te permite añadir una fuente o un comentario sin dificultar la lectura de la frase. Coloca el cursor donde quieras la referencia, elige Insertar > Nota al pie, escribe la nota y elige Insertar. La primera nota añade un encabezado Notas al pie al final del documento. Puedes cambiar ese encabezado y editar las definiciones que aparecen debajo. El cursor permanece justo después de la referencia para que puedas seguir escribiendo.

También puedes escribir una nota al pie directamente. Por ejemplo, añade [^map] después de una indicación de una ruta a pie. En una línea aparte, escribe [^map]: Ruta comprobada con el mapa de senderos de la ciudad. La etiqueta conecta la indicación con su fuente. Para una nota más larga, añade cuatro espacios o una tabulación al principio de cada línea de continuación.

En Renderizar, HTML y EPUB, sigue una referencia para ir a su entrada en la lista numerada de notas. Si la primera nota se cita dos veces, sus referencias son 1a y 1b. Para volver a la segunda referencia, elige la flecha de retorno etiquetada como 1b. El nombre de su enlace es "Volver a 1b". PDF reúne las notas al final de cada documento de origen. Word coloca las notas al pie editables en la página que contiene la primera referencia. Al combinar documentos, las etiquetas de cada documento se refieren a sus propias notas.

## Biblioteca y almacenamiento

### Guardado y almacenamiento

ghostWriter guarda lo que escribes después de una pausa y cuando la app pasa a segundo plano. Elige Acciones de archivo > Guardar ahora para guardar de inmediato. El Manual de ayuda te pregunta si quieres guardar los cambios al salir.

En Ajustes > Archivos > Almacenamiento de documentos puedes trasladar la biblioteca entre En este dispositivo y iCloud Drive. En Archivos, abre En mi iPhone, En mi iPad o iCloud Drive y luego la carpeta ghostWriter Markdown. Elige Importar en la biblioteca para copiar archivos desde otra ubicación.

### Buscar y organizar documentos

Si recuerdas una frase de un documento, introdúcela en la búsqueda de la Biblioteca. La búsqueda comprueba tanto los nombres de archivo como el texto de los documentos.

Usa Ordenar para elegir el criterio (Ordenar por) y el sentido (Ascendente o Descendente). La Biblioteca y cada carpeta recuerdan su propia ordenación. Última apertura ordena los documentos según la última vez que se abrieron en el editor.

Elige el orden Manual para organizar los elementos a tu gusto. Con la búsqueda vacía y al menos dos elementos disponibles, elige Editar, mueve los elementos con los controles de reordenación y elige Terminar edición. Las carpetas y los documentos sin fijar se pueden organizar juntos.

Fijar mantiene los documentos al principio del grupo de documentos. En el orden Manual, los documentos fijados se pueden reordenar dentro de su propio grupo.

Mantén pulsado un archivo o una carpeta para abrir sus acciones, o utiliza las acciones de VoiceOver. Estas incluyen renombrar, mover y eliminar; los archivos también ofrecen acciones como duplicar y compartir.

Eliminar mueve un elemento a Eliminados. Restaurar lo devuelve a su carpeta anterior si esta sigue existiendo o, de lo contrario, a Documentos. Al eliminar y restaurar una carpeta, su contenido permanece junto. La eliminación permanente no se puede deshacer.

### Número de palabras de un archivo

Elige Número de palabras en las acciones de un archivo para contar sus palabras, frases y caracteres. Los caracteres incluyen los signos de Markdown, los espacios y los saltos de línea. Puedes contar cualquier archivo individual, incluso uno excluido de las compilaciones.

### Estadísticas de carpetas

Para comprobar la longitud de varios documentos a la vez, elige Número total de palabras en las acciones de su carpeta. El total incluye los archivos Markdown de las subcarpetas y respeta las opciones de compilación guardadas. El resultado muestra palabras, frases, caracteres y el número de documentos contados.

Elige Cancelar para detener el recuento. Total parcial enumera los archivos que la app no ha podido leer.

### Gestos táctiles

Sin VoiceOver, desliza un documento hacia la izquierda para Compartir y Eliminar o hacia la derecha para Fijar o Desfijar. Con VoiceOver, usa las acciones del documento. Si falla una descarga, aparece Reintentar descarga.

Sin VoiceOver, desliza una carpeta hacia la izquierda para Mover y Eliminar o hacia la derecha para Renombrar. Mantén pulsado un elemento para abrir el menú de acciones. Con VoiceOver, usa las acciones de la carpeta.

## Accesibilidad y ajustes

### VoiceOver

En Ajustes > Ajustes de VoiceOver, elige Verbosidad del editor. Medio anuncia cambios en las listas, la sangría y las acciones de Insertar. Completa también anuncia las estructuras de Markdown terminadas. Elige Desactivada para silenciar estos anuncios de edición.

Usa Verbosidad de la lista de archivos para elegir Fechas de creación, Fechas de modificación y Estado de compilación en las filas de la Biblioteca. Estado de compilación muestra una marca de verificación o un signo menos dentro de un círculo y anuncia Incluido en las compilaciones o Excluido de las compilaciones.

Activa Navegación por encabezados con deslizamiento para moverte entre los encabezados del editor. Si tienes disponibles los gestos de tres dedos, desliza tres dedos hacia la derecha para ir al siguiente encabezado o hacia la izquierda para ir al anterior. La entrada braille en pantalla utiliza sus propios gestos.

Abre las acciones de VoiceOver en un archivo, una carpeta o el encabezado de una carpeta abierta para acceder a sus comandos.

### Atajos de teclado

Activa Atajos de teclado en Ajustes, dentro de Edición, para utilizar los comandos de la app con un teclado físico.

En la biblioteca, Comando-N crea un documento, Comando-Mayúsculas-I importa archivos y Comando-coma abre Ajustes.

En el editor, usa Comando-S para Guardar ahora, Comando-Mayúsculas-F para Buscar y reemplazar, Comando-R para Renderizar, Comando-Mayúsculas-O para Esquema, Comando-Mayúsculas-I para Insertar, Comando-Mayúsculas-J para Ir a la línea y Comando-W para cerrar el editor.

Pulsa Escape para ocultar el teclado del editor.

### Ajustes

Elige dónde empezar en Al abrir la app. Puedes empezar en la Biblioteca, crear un documento nuevo o retomar el último documento donde lo dejaste. Al iniciar un documento nuevo establece la opción predeterminada para nombrarlo.

En Edición, elige Indentación, Listas automáticas y Atajos de teclado. En Apariencia, elige Tema y Fuente del editor.

Activa Barra de estado y elige Personalizar barra de estado para seleccionar la información que aparece debajo del editor. Activa Frases para mostrar su recuento. Activa Sonido de renderizado para reproducir un sonido al renderizar.

En Exportar, elige Usar puntuación inteligente y Separador temático. Elige Establecer valores predeterminados de eBraille para reutilizar los metadatos en nuevas exportaciones.

## Compartir y crear compilaciones

### Compartir un documento

En el editor, elige Acciones de archivo > Compartir y, después, un formato de exportación. Cuando el archivo esté listo, elige una app o Guardar en Archivos en la hoja para compartir. Las acciones de los archivos de la biblioteca también permiten compartir.

Elige Markdown para seguir editando el código fuente, Texto sin formato para obtener texto sin marcas Markdown, HTML para un documento web, Documento de Word para un archivo de Word o PDF para páginas fijas. EPUB es un libro electrónico con redistribución del contenido, PowerPoint es una presentación, y eBraille y Formato Braille Ready ofrecen contenido en braille.

Para combinar varios documentos en un único archivo de salida, elige Exportar compilación… en su carpeta.

### Exportación de compilación

Una compilación reúne varios documentos en un solo archivo. Por ejemplo, puedes guardar un archivo por reunión y compartir las notas del mes como un único PDF. Elige Exportar compilación… en el menú contextual de la carpeta o en sus acciones de VoiceOver. Dentro de una carpeta abierta, puedes usar las acciones de su encabezado. Introduce un nombre para el archivo exportado y elige un formato.

Usa los interruptores de Archivos y carpetas para seleccionar qué incluir. Expande una carpeta para elegir archivos individuales. Desactiva una carpeta para excluir todo su contenido de esta exportación. Si vuelves a activarla, se restauran las selecciones individuales.

El orden inicial procede del orden Manual guardado, independientemente del orden actual de la biblioteca o de los documentos fijados. Elige Editar para reorganizar los archivos y las carpetas y, después, Terminar edición para volver a la selección. Al mover una carpeta, su contenido se mueve junto con ella. Estos cambios solo se aplican a esta exportación.

Para guardar una preferencia de inclusión para futuras exportaciones, utiliza Excluir de las compilaciones o Incluir en las compilaciones en las acciones de un archivo o una carpeta de la biblioteca, en las acciones del encabezado de una carpeta abierta o en Acciones de archivo del editor. Estas exclusiones guardadas también se aplican a los totales de palabras, frases y caracteres de las carpetas. Al exportar una carpeta directamente, siempre se utiliza esa carpeta como ámbito, aunque esté excluida de las compilaciones de su carpeta superior.

Cada documento usa como título su primer encabezado de nivel 1 en el cuerpo principal. El texto introductorio permanece antes de ese encabezado. Si el documento no tiene un encabezado de nivel 1 en el cuerpo principal, se usa el nombre del archivo como título. Las etiquetas de las notas al pie pertenecen al documento en el que las escribiste, por lo que dos archivos pueden usar [^source] para notas distintas.

Word y PDF ofrecen Iniciar cada documento en una página nueva. Desactívalo para que los documentos continúen uno tras otro. En Word, un párrafo vacío separa los documentos, como si pulsaras Intro dos veces entre ellos.

Conservar la estructura de encabezados de cada documento mantiene los niveles de encabezado de cada documento. Desactívalo para mantener solo el título del primer documento en el nivel 1 y bajar los demás encabezados un nivel. Los encabezados de nivel 6 permanecen en el nivel 6, por lo que los encabezados originales de los niveles 5 y 6 pueden quedar en el mismo nivel. Esta opción está disponible para Word, PDF, HTML, Markdown, EPUB y eBraille.

Elige las opciones del formato y, después, Exportar y compartir…. El progreso de preparación identifica el documento actual y cuántos documentos se han preparado, incluidas las descargas necesarias de iCloud. A continuación, la app crea el archivo y abre la hoja para compartir. Cancelar detiene la exportación. Si no se puede leer un documento o un archivo enlazado, la app informa de un error.

Si el resultado es un ZIP, extráelo antes de abrir el documento y conserva los archivos extraídos juntos para que las imágenes y los adjuntos enlazados sigan disponibles. Los temas específicos de cada formato explican los estilos de Word, la estructura de las presentaciones, los libros electrónicos y los ajustes de braille.

### Puntuación inteligente en las exportaciones

Activa Ajustes > Exportar > Usar puntuación inteligente para convertir las comillas y los apóstrofos rectos en tipográficos, y tres puntos en un signo de puntos suspensivos (…). Se aplica a las exportaciones individuales y a las compilaciones en todos los formatos.

El código, los destinos de los enlaces y las rutas de las imágenes no se modifican. Se conservan la puntuación tipográfica y los puntos suspensivos que ya existan. Los guiones y las secuencias de cuatro o más puntos no se convierten. En la salida en braille, la puntuación se convierte antes de la transcripción.

Revisa el resultado antes de publicarlo. La conversión usa el texto circundante para interpretar la puntuación y puede confundir citas poco habituales, apóstrofos iniciales, abreviaturas o símbolos de medida. Revisa el estilo de las comillas y el espaciado en los textos multilingües.

En la exportación a Markdown, activar esta opción también puede cambiar la escritura y el espaciado de la sintaxis Markdown. Déjala desactivada cuando necesites una copia sin cambios del Markdown de un solo documento.

### Formatos de texto, PDF y libros electrónicos

Markdown conserva la sintaxis Markdown editable. Una compilación combina los originales en Markdown normalizado, lo que puede cambiar la sintaxis y el espaciado. Si se incluyen recursos en un ZIP, extráelo y conserva los archivos juntos.

Texto sin formato elimina la sintaxis Markdown y conserva una estructura legible. Los encabezados de nivel 1 y 2 se subrayan, los de niveles inferiores indican su nivel, las listas conservan las viñetas y los números, y las tablas se convierten en columnas alineadas.

Ajustes > Exportación > Separador temático sustituye las separaciones temáticas de Markdown por el adorno que elijas en las exportaciones a Texto sin formato y Word. Con «Ninguno», se omiten. En Texto sin formato, los caracteres se centran con espacios dentro de 72 columnas; su aspecto final depende de la fuente y de la app con la que se abra el archivo.

Al exportar a HTML o PDF, activa Tabla de contenido antes de elegir Exportar y compartir…. El interruptor está desactivado por defecto y también está disponible para las compilaciones. La tabla utiliza todos los niveles de encabezado no vacíos en su orden final de exportación, omite el título inicial y no se incluye si no quedan entradas. HTML coloca una sección desplegable Tabla de contenido después del título inicial, cerrada por defecto. Activa su resumen para mostrar u ocultar los enlaces de encabezados anidados. PDF añade entradas enlazadas con los números de página finales y comienza el contenido restante en una página nueva después de la tabla. En estos formatos, un Encabezado 2 que siga al título es una entrada normal de la tabla de contenido.

El formato HTML conserva la estructura del documento y las descripciones de las imágenes e incrusta las imágenes adjuntas compatibles. En Estilo HTML, elige Ninguno para omitir la hoja de estilo de la app, Estándar para usar un tema sencillo o ghostWriter para aplicar el tema de la app. El estilo ghostWriter se adapta al modo claro u oscuro de quien lee. Estándar y ghostWriter incluyen los estilos en el archivo exportado y funcionan sin conexión. El tamaño del texto depende de la app con la que se abra el archivo.

En Salida HTML, elige Documento completo para crear una página web independiente o Solo contenido para pegarlo en una página existente. Solo contenido omite la estructura externa del documento y la hoja de estilo de la app, pero conserva tus bloques de estilo y los estilos en línea. Esta opción se aplica tanto a Copiar código HTML como a Exportar y compartir… Los enlaces a imágenes de internet conservan sus URL originales. Los enlaces a los encabezados funcionan con o sin tabla de contenido.

Al exportar un documento HTML completo, tus bloques de estilo se colocan en el elemento head, después de la hoja de estilo elegida. Con Ninguno se conserva tu CSS y se omite la hoja de estilo de la app. EPUB también conserva el HTML compatible y tu CSS. El resultado depende de la app de lectura. En una compilación, tus estilos se aplican al documento completo.

Elige Copiar código HTML para copiar la salida HTML seleccionada como texto sin formato, incluidas sus etiquetas, con el estilo y las opciones de la tabla de contenido que hayas elegido. Pégalo en un editor de código o en un campo de código HTML. Elige Exportar y compartir… para guardar o compartir el archivo HTML. La copia incluye las imágenes incrustadas, pero no los archivos adjuntos enlazados por separado; utiliza los archivos exportados cuando necesites esos adjuntos.

PDF produce páginas fijas etiquetadas con encabezados, listas, tablas y descripciones de imágenes. Las páginas utilizan tamaño Carta de EE. UU. con márgenes de una pulgada. Los encabezados permanecen junto al texto siguiente y las filas de las tablas no se dividen.

Al usar VoiceOver en macOS con un PDF de una sola página, al activar el enlace de una nota al pie o su enlace de retorno, el cursor de lectura puede quedarse en el enlace de origen o situarse cerca del destino. El cursor no siempre llega a la nota o a la referencia exacta.

EPUB produce un libro electrónico con redistribución del contenido, navegación por encabezados y enlaces activos. Para publicaciones braille, consulta Exportaciones a braille.

Las exportaciones a Word, PDF, PowerPoint, texto sin formato y braille se basan en la estructura del documento y prescinden del diseño CSS. Conservan los encabezados, párrafos, énfasis, enlaces, listas, tablas y descripciones de imágenes compatibles. Las secciones desplegables se convierten en secciones normales. El resumen pasa a ser un encabezado y se incluye todo el contenido, aunque la sección esté plegada en Renderizar. Las secciones anidadas se convierten en subsecciones hasta el nivel 6. Estos formatos omiten los colores, la posición y otras reglas visuales de CSS.

## Word y PowerPoint

### Importar documentos de Word

Elige Importar en la Biblioteca y selecciona un archivo .docx. Los encabezados, las listas, las tablas, las citas, el código, los enlaces y las notas al pie se convierten a Markdown. Se conservan la negrita, la cursiva, el tachado y el subrayado. El subrayado utiliza la etiqueta <u>.

La copia importada conserva las referencias a notas al pie en el texto y reúne sus definiciones al final. El control de cambios se interpreta como si se hubieran aceptado las modificaciones.

Las imágenes adjuntas se guardan junto al archivo Markdown con sus descripciones. Si una imagen necesita una descripción, el resultado de la importación la identifica para que puedas añadirla.

Las imágenes vinculadas en archivos de Word deben estar en la misma carpeta que el archivo de Word o en una de sus subcarpetas. Colócalas allí antes de importar el archivo o incrústalas en el documento de Word.

### Exportación a Word

Para exportar el documento abierto, elige Acciones de archivo > Compartir > Documento de Word. Para combinar documentos, elige Exportar compilación… en una carpeta y selecciona Documento de Word. Cuando el archivo esté listo, compártelo o elige Guardar en Archivos.

Puedes seguir trabajando con la estructura que has creado en Markdown. Usa la navegación por encabezados de Word para moverte entre secciones, editar elementos de listas o añadir filas a una tabla. La primera fila contiene los encabezados de columna. Se conservan los enlaces y el formato del texto, y las citas y el código tienen sus propios estilos de párrafo.

Los elementos de las listas de tareas empiezan por Completada o No completada. Las notas al pie de Markdown se convierten en notas al pie editables de Word. Las referencias repetidas apuntan a la misma nota.

Ajustes > Exportación > Separador temático permite elegir un adorno centrado para las separaciones temáticas de Markdown, como --- en una línea independiente. Ninguno omite el separador. La misma opción se aplica a Texto sin formato y a las compilaciones, salvo que la hoja de estilo de Word seleccionada especifique thematicBreak.

Elige Hoja de estilo de Word en el exportador para aplicar una hoja de estilo JSON con nombre.

### Hoja de estilo de Word

Una hoja de estilo de Word te permite reutilizar el formato en distintos documentos. Por ejemplo, puedes dar un tamaño de letra mayor y un interlineado más amplio a unos materiales de lectura. Al exportar un documento o una compilación, elige Letra grande, Formato estándar de Word o tu propia hoja de estilo en el selector Hoja de estilo de Word. Tu elección se mantiene para la siguiente exportación a Word.

Abre las opciones de exportación a Word para crear la carpeta Word Stylesheets. En Archivos, abre ghostWriter Markdown > Word Stylesheets y añade tu archivo JSON. Dale un nombre que reconozcas en el selector. También puedes usar un archivo word-theme.json existente.

El exportador comprueba los archivos y explica las opciones no válidas o no disponibles. Corrige el problema indicado o elige Formato estándar de Word. El archivo seleccionado se vuelve a leer al exportar, por lo que los cambios se aplican a la siguiente exportación.

Las definiciones opcionales title y subtitle solo dan formato a un Encabezado 1 inicial seguido inmediatamente por un Encabezado 2, permitiendo líneas vacías entre ambos. Deben estar presentes las dos definiciones. Cuando se cumplen estas condiciones, el Encabezado 1 proporciona el título aunque el nombre del archivo sea distinto. Si hay contenido intermedio, falta una definición o falta un encabezado, ambos encabezados conservan el formato estándar. Siguen siendo Encabezado 1 y Encabezado 2 de Word para la estructura y la navegación por encabezados.

En las compilaciones, solo el primer documento de origen puede proporcionar el par inicial de título y subtítulo. Debe estar activada la opción Conservar la estructura de encabezados de cada documento. Utiliza los encabezados del texto de origen para ese par.

Una hoja de estilo puede sustituir el separador temático global en Word, añadir sangría y paginación a los párrafos e incluir encabezados, pies de página y números de página. Texto sin formato sigue utilizando el separador temático global. Las fuentes no se incrustan, por lo que Word puede sustituir una fuente que no esté disponible.

#### Referencia de hojas de estilo de Word

Todas las hojas de estilo deben contener version con el número 1. Los campos opcionales de nivel superior son body, headings, quote, code, list, table, page, title, subtitle, thematicBreak, header, footer, differentFirstPage, paragraphAfterHeading, metadata y tableOfContents. Usa los nombres exactos de los campos y respeta las mayúsculas y minúsculas. El objeto headings acepta claves del 1 al 6, escritas entre comillas, para dar estilo a los niveles de encabezado resultantes de Word después de los cambios de nivel de las compilaciones.

Los objetos body, cada encabezado, quote, code, list y table admiten font, size, color, bold, italic, spaceBefore, spaceAfter, lineSpacing y alignment. font es un nombre como Georgia o Arial, de 1 a 128 caracteres y sin caracteres de control. size va de 1 a 200 puntos y se redondea al medio punto más cercano. color contiene seis dígitos hexadecimales sin #, como 203864. bold e italic son true o false, sin comillas.

SpaceBefore y spaceAfter establecen el espaciado de los párrafos de 0 a 720 puntos. Usa los nombres JSON spaceBefore y spaceAfter, con s minúscula inicial. LineSpacing es un multiplicador de 0.5 a 5, como 1.5 para un interlineado de uno y medio; su nombre en JSON es lineSpacing. alignment puede ser left, center, right o justify, entre comillas. El espaciado y la alineación de code se aplican a los párrafos de los bloques de código; el código en línea solo utiliza los ajustes font, size, color, bold e italic.

El objeto page admite width, height, top, right, bottom y left, todos en puntos. Una pulgada equivale a 72 puntos. width y height deben estar entre 144 y 1584 puntos. Cada margen debe estar entre 0 y 720 puntos y dejar al menos 72 puntos de ancho y de alto para el contenido. Sin ajustes de página, la exportación a Word utiliza tamaño Carta de EE. UU., de 612 por 792 puntos, con márgenes de 72 puntos. Las medidas de párrafos y páginas se redondean a la vigésima parte de un punto más cercana.

Los estilos de párrafo heredan los ajustes de body, salvo que un estilo más específico proporcione su propio valor. Se mantienen los tamaños estándar de los encabezados, los encabezados en negrita y el código monoespaciado, a menos que se sustituyan en sus objetos respectivos. Los ajustes de list dan formato al texto y los párrafos de las listas; la numeración, los números iniciales y la anidación siguen el original. Los ajustes de table dan formato al texto y los párrafos de las tablas; los bordes y la estructura de la fila de encabezado mantienen el formato estándar.

El archivo JSON debe ocupar 64 KiB o menos. Incluye solo los ajustes que quieras cambiar. Los campos desconocidos, las versiones no admitidas, los tipos de valor incorrectos y los valores fuera de rango impiden exportar a Word y producen un error. Corrige el ajuste indicado en word-theme.json y vuelve a exportar, o elige Formato estándar de Word. JSON requiere comillas dobles alrededor de los nombres de campo y los valores de texto; no admite comentarios ni comas finales.

tableOfContents activa una tabla de contenido en Word cuando está presente; omítelo para no incluirla. Sus campos opcionales son title (de 1 a 128 caracteres en una sola línea; por defecto, Table of Contents, traducido al idioma de la app), minimumLevel (por defecto, 1), maximumLevel (por defecto, 3), pageNumbers (por defecto, true) y pageBreakAfter (por defecto, true). Los niveles de encabezado deben estar entre 1 y 6, y minimumLevel no puede ser mayor que maximumLevel. La tabla de contenido aparece después del título inicial y de cualquier subtítulo reconocido, sin incluir ninguno de los dos entre sus entradas. Un encabezado normal de nivel 2 sigue siendo una entrada si los estilos title y subtitle no están ambos definidos. Las compilaciones utilizan sus niveles de encabezado finales de exportación.

La tabla de contenido incluye enlaces. En Word, actualiza toda la tabla después de abrir o editar el documento para calcular sus números de página.

widowControl pide a Word que mantenga al menos dos líneas de párrafo juntas en la parte superior e inferior de una página. keepLinesTogether pide a Word que mantenga un párrafo en una sola página cuando quepa. Son distintas de keepWithNext, que mantiene un párrafo junto al siguiente. Establécelas en body o en un estilo de párrafo concreto. Word determina la paginación según las fuentes y los ajustes de página disponibles al abrir el documento.

paragraphAfterHeading contiene headingLevels, una matriz no vacía de números distintos del 1 al 6, y firstLineIndent, un número de 0 a 720 puntos. Por ejemplo, establece headingLevels en [1, 2] y firstLineIndent en 0 para quitar la sangría del primer párrafo de texto después de Encabezado 1 o Encabezado 2, mientras body.firstLineIndent proporciona la sangría normal. Las líneas vacías se ignoran. Un nuevo encabezado sustituye al anterior; una lista, tabla, cita, bloque de código, separador temático o imagen pone fin a la regla. La regla se aplica a los párrafos de texto del mismo documento de origen. Los niveles de encabezado son los niveles finales de Word después de los cambios de nivel de la compilación.

Para usar marcadores de posición, usa el campo template en header o footer en lugar de text y pageNumber. Una plantilla acepta hasta 1024 caracteres en una sola línea, con los marcadores {{title}}, {{subtitle}}, {{author}}, {{heading1}}, {{heading2}}, {{pageNumber}} y {{date}}. Los nombres distinguen mayúsculas y minúsculas. Los marcadores desconocidos y las llaves sin pareja producen errores. El texto existente sigue siendo literal y nunca expande marcadores.

metadata acepta cadenas opcionales title, subtitle y author, cada una de hasta 1024 caracteres en una sola línea. El marcador title utiliza metadata.title o, si se omite, el título de exportación. Subtitle y author utilizan los valores de metadatos correspondientes o texto vacío si se omiten. Los metadatos proporcionan información de exportación sin insertar una portada ni cambiar el Markdown. Son independientes de los estilos de párrafo title y subtitle. Cuando falta un valor, se conserva la puntuación que rodea al marcador en la plantilla. El marcador date es la fecha de exportación en UTC, escrita como YYYY-MM-DD.

El marcador pageNumber crea un campo PAGE de Word. heading1 y heading2 crean campos STYLEREF de Word que utilizan los estilos Encabezado 1 y Encabezado 2 exportados. En la vista de diseño de impresión de Word, buscan el primer encabezado coincidente de la página, después en las páginas anteriores y, por último, en las siguientes. Un nivel de encabezado ausente del documento produce texto vacío. Word evalúa estos campos al distribuir el documento en páginas; otros lectores o vistas previas pueden mostrar valores guardados en caché. Actualiza los campos en Word antes de la impresión o distribución final. El formato opcional de título y subtítulo conserva la estructura de encabezados y, por tanto, también participa en estos campos.

Los estilos de párrafo aceptan firstLineIndent en puntos de 0 a 720, además de true o false para pageBreakBefore, pageBreakAfter, keepWithNext, widowControl y keepLinesTogether. Omite una propiedad para heredar su valor. Page break after inserta un salto de página después del párrafo. El objeto table no acepta pageBreakBefore ni pageBreakAfter; no se insertan saltos de página dentro de las celdas de tabla. Los estilos de encabezado pueden usar keepWithNext para mantenerse junto al párrafo siguiente.

Los objetos opcionales title y subtitle admiten las mismas propiedades que los demás estilos de párrafo. Define ambos para activar el formato del par inicial. El ejemplo predeterminado y la hoja de estilo Large Print omiten ambos.

thematicBreak admite behavior con los valores separator, omit o pageBreak. Para separator, proporciona text con entre 1 y 128 caracteres en una sola línea. Omite text para los demás comportamientos. Si thematicBreak no está presente, se aplica el separador temático global.

header y footer admiten text, pageNumber y alignment. text contiene texto literal de un máximo de 1024 caracteres en una sola línea. pageNumber es true o false y añade un número de página automático de Word después del texto. Incluye en el texto los espacios que quieras, como Página seguida de un espacio. alignment puede ser left, center o right; el valor predeterminado es left.

Establece differentFirstPage en true para dejar vacíos el encabezado y el pie de la primera página. Los encabezados, pies y la numeración de páginas se aplican a todo el documento exportado, incluidas las compilaciones. Las distancias del encabezado y del pie son de 18 puntos desde el borde de la página; deja suficiente margen para su texto. Usa marcadores de encabezado para repetir los títulos de capítulo en los encabezados o pies de página.

Ejemplo de hoja de estilo predeterminada:

```json
{
  "version": 1,
  "body": { "font": "Georgia", "size": 12, "color": "202020", "spaceAfter": 8, "lineSpacing": 1.15 },
  "headings": {
    "1": { "font": "Arial", "size": 24, "color": "203864", "bold": true, "spaceBefore": 12, "spaceAfter": 8 },
    "2": { "font": "Arial", "size": 18, "color": "203864", "spaceBefore": 10, "spaceAfter": 6 },
    "3": { "size": 15 },
    "4": { "size": 13 },
    "5": { "size": 12 },
    "6": { "size": 12, "italic": true }
  },
  "quote": { "italic": true, "spaceBefore": 6, "spaceAfter": 6 },
  "code": { "font": "Courier New", "size": 10, "alignment": "left" },
  "list": { "spaceAfter": 4 },
  "table": { "font": "Arial", "size": 11 },
  "page": { "width": 612, "height": 792, "top": 72, "right": 72, "bottom": 72, "left": 72 }
}
```

### Importación de PowerPoint

Para convertir una presentación en notas que puedas editar, elige Importar y selecciona el archivo .pptx. Elige el contenido que quieras y después Importar como Markdown. Puedes seleccionar varias presentaciones a la vez. Cada una se convierte en un documento separado en la carpeta actual.

Selecciona texto de diapositivas, tablas, imágenes, notas del presentador, formato y enlaces según necesites. Otras opciones incluyen diapositivas ocultas, imágenes decorativas, números de diapositiva, fechas, encabezados y pies de página. Para obtener notas del presentador con los títulos de las diapositivas, selecciona Notas del presentador y desactiva Texto de las diapositivas, Tablas e Imágenes.

El título de la presentación se convierte en un encabezado de nivel 1. Los títulos de las demás diapositivas se convierten en encabezados de nivel 2. Las diapositivas sin título utilizan su número original. Las notas del presentador aparecen después de tres asteriscos en una línea independiente.

Las listas conservan sus niveles de anidación. Las tablas con celdas combinadas se convierten en filas con etiquetas. Las imágenes conservan las descripciones disponibles. Revisa el orden de los objetos en las diapositivas con varias columnas.

Usa un archivo .pptx sin bloquear de hasta unos 537 MB, con un máximo de 500 diapositivas y 4096 entradas internas.

### Exportación a PowerPoint

PowerPoint crea una presentación .pptx panorámica. Un encabezado de nivel 1 antes de la primera diapositiva da título a la presentación. El contenido anterior al primer encabezado de nivel 2 aparece en la diapositiva de título. Cada encabezado de nivel 2 inicia y titula una diapositiva nueva. Los encabezados de niveles inferiores y los párrafos se convierten en texto de la diapositiva. Escribe tres asteriscos solos en una línea para iniciar las notas del presentador, que continúan hasta el siguiente encabezado de nivel 2.

PowerPoint conserva las listas con viñetas y numeradas, incluidos sus niveles anidados. Las listas de tareas se convierten en elementos que empiezan por Completada o No completada. Los enlaces siguen siendo activables, incluidos los de las celdas de tabla. Las citas se convierten en párrafos precedidos de Cita, y los bloques de código se convierten en texto monoespaciado sin resaltado de sintaxis.

Las tablas de PowerPoint se convierten en tablas editables con una fila de encabezado. Se conservan la alineación de las columnas, el formato de texto compatible y los enlaces. Las tablas utilizan el tema seleccionado y el texto se ajusta dentro de las celdas. Las tablas y el texto que las rodea mantienen el orden de Markdown. Las imágenes referenciadas dentro de las celdas aparecen como imágenes independientes en la diapositiva. Las tablas de las notas del presentador permanecen como filas de texto con etiquetas.

PowerPoint incluye las imágenes adjuntas desde Archivos o la fototeca y las imágenes PNG, JPEG o SVG enlazadas mediante direcciones HTTPS. Las imágenes conservan su texto alternativo. Las imágenes SVG se convierten en imágenes PNG de alta resolución y conservan sus colores y transparencia. Las imágenes no disponibles, no válidas o demasiado grandes se omiten, mientras que el resto de la presentación se exporta.

PowerPoint permite hasta cuatro imágenes incluidas por diapositiva. Si una diapositiva contiene demasiado texto, demasiadas imágenes o una tabla demasiado ancha o alta, divide el contenido con otro encabezado de nivel 2.

Elige Tema de la presentación y Familia de fuentes para definir la apariencia de la presentación. Estas opciones se recuerdan para futuras exportaciones. Los temas afectan a los fondos, el texto y los enlaces de las diapositivas; los colores de las imágenes no cambian.

## Exportaciones a braille

### Exportaciones a braille

Elige eBraille para una publicación braille con redistribución del contenido, navegación por encabezados y enlaces activos, o Formato Braille Ready para braille con una distribución fija. Los nombres de archivo resultantes terminan en .ebrl y .brf, respectivamente.

Para eBraille, selecciona un código braille e introduce el autor, el productor, la fecha de copyright y si la exportación contiene el documento completo. Introduce la fecha como un año, un año y un mes o una fecha completa, por ejemplo, 2026, 2026-04 o 2026-04-17.

Los datos adicionales de eBraille incluyen la obra de origen, la editorial, los derechos, el tema, la descripción y el nivel educativo.

Formato Braille Ready crea braille con una distribución fija y un nombre de archivo terminado en .brf. Elige Línea braille o Imprimir en papel. Página estándar utiliza 40 celdas por 25 líneas. Selecciona Página braille personalizada para elegir otra cantidad de celdas y líneas. Las listas utilizan viñetas braille, las tablas se convierten en filas con etiquetas, las tareas indican Completada o No completada y las imágenes se convierten en descripciones con etiquetas.

Para las páginas impresas en braille, Incluir números de página braille coloca cada número en la esquina inferior derecha y reserva la última línea. Desactívalo para utilizar todas las líneas seleccionadas para el contenido del documento. Configura el tamaño del papel, los márgenes físicos, los márgenes de encuadernación y la impresión a una cara o interpunto en el software de impresión braille.

Formato Braille Ready escribe el texto de un enlace seguido de su dirección entre paréntesis. Si el texto del enlace ya es la dirección, aparece una sola vez. Los enlaces internos del documento incluyen el texto del enlace sin la dirección del fragmento. eBraille y EPUB conservan los enlaces activos.

Elige braille inglés unificado, braille estadounidense (EBAE) o braille español de grado 1 o 2, o braille alemán de grado 0 (Basisschrift), grado 1 (Vollschrift) o grado 2 (Kurzschrift). El grado 0 del braille alemán no tiene contracciones, el grado 1 tiene contracciones parciales y el grado 2 es contraído. Para los documentos en alemán, se sugiere inicialmente el grado 1. Los bloques de código conservan los saltos de línea y el espaciado, y utilizan braille sin contracciones. Para los documentos en neerlandés se sugiere el braille neerlandés de seis puntos sin contracciones.

La app recuerda el grado de braille, el nombre del productor y la última distribución de Formato Braille Ready. Una compilación utiliza un único código braille seleccionado para todo el resultado, incluidos los documentos con distintos idiomas de origen. La numeración de páginas continúa a lo largo del BRF combinado.
