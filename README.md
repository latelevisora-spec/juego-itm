# 12 razones para estudiar en el ITM: versión para celulares

Juego de memoria para dos personas, cada una en su celular, con tablero compartido en tiempo real. Lo desarrolló Promoción Institucional del ITM para ferias y stands.

- Juego: https://latelevisora-spec.github.io/juego-itm/
- Panel de datos (con usuario y contraseña): https://latelevisora-spec.github.io/juego-itm/admin/

## Cómo se juega

Una persona toca "Crear partida" y le aparece un código de 4 números con un QR. La otra escanea el QR o escribe el código en "Unirme a una partida". Juegan por turnos en el mismo tablero de 16 cartas: en cada partida aparecen 8 de las 12 razones, elegidas al azar. Si haces pareja, sigues; si fallas, pasa el turno. Cuando el rival destapa una carta, tu celular la muestra en grande. La partida dura 5 minutos.

## Contenido del repositorio

- `index.html`: el juego, listo para publicar (incluye las librerías y el logo).
- `admin/index.html`: panel para descargar los datos en Excel y borrarlos después de guardarlos en SharePoint.
- `fotos/`: las 12 fotos de las cartas (600 x 400).
- `src/`: código fuente. `src.html` (juego), `admin_src.html` (panel), `cartas_icon.js` (textos de las 12 razones e íconos), `build.py` (arma los archivos publicables), `vendor/` (supabase-js, qrcode-generator, SheetJS) y `assets/` (logo).
- `docs/IMPLEMENTACION_SISTEMAS.md`: guía técnica para que la Oficina de Tecnología e Informática lo lleve a un servidor institucional.
- `docs/schema.sql`: tablas, permisos y políticas de la base de datos.

## Probar en un solo computador

Abre `index.html?local=1` en dos pestañas del mismo navegador. En ese modo la sincronización va entre pestañas y no se guardan datos.
