# Implementación institucional: juego "12 razones para estudiar en el ITM" (celulares)

Documento para la Oficina de Tecnología e Informática del ITM. Solicitante: Henry Barrera, Promoción Institucional.

## 1. Qué es

Aplicación web estática (HTML, CSS y JavaScript, sin servidor propio) con dos páginas:

| Página | Archivo | Uso |
|---|---|---|
| Juego | `index.html` | Dos aspirantes juegan desde sus celulares. Se inscriben con correo, nombre y autorización de datos. |
| Panel | `admin/index.html` | Promoción descarga los datos en Excel y los borra después de guardarlos en SharePoint. |

Hoy está publicada como piloto en GitHub Pages y usa un proyecto de Supabase en una cuenta personal de Henry Barrera. Lo que se pide es trasladarla a infraestructura del ITM: dominio institucional y una base de datos administrada por el ITM.

## 2. Arquitectura

```
Celular A (crea la partida) ──┐                       ┌── Celular B (se une)
        anfitrión: lleva el   │   canal en tiempo real│
        estado oficial        ├── Supabase Realtime ──┤
                              │   (broadcast)         │
        inserta registros ────┴── PostgreSQL (tablas  ┴── inserta registros
                                  inscripciones y partidas)
Panel (admin) ── inicia sesión ── lee y borra registros (solo correos administradores)
```

Dependencias externas:
- Supabase: Realtime (canales broadcast y presence) para sincronizar los dos celulares, PostgreSQL para los registros y Auth (correo y contraseña) para el panel.
- Google Fonts (Montserrat y Nunito Sans). Si no cargan, se usa la fuente del sistema.
- Las librerías supabase-js 2.121.0, qrcode-generator 1.4.4 y SheetJS 0.18.5 van incluidas dentro de los HTML.

## 3. Datos personales

- Se recogen correo, nombre y autorización (Ley 1581 de 2012). El texto de autorización está en `src/src.html` y debe validarlo Jurídica, porque buena parte del público son menores de edad.
- Por el canal en tiempo real solo viajan el código de sala, el orden de las cartas, los turnos y el primer nombre de cada jugador. No se guardan.
- Los registros quedan en la base hasta que Promoción los descarga y borra desde el panel. Después se archivan en SharePoint del ITM.
- Seguridad por filas (RLS): con la llave pública solo se puede insertar. Leer y borrar exige iniciar sesión con un correo de la tabla `admins`. Ver `docs/schema.sql`.

## 4. Base de datos

`docs/schema.sql` crea:
- `inscripciones` (fecha, hora, correo, nombre, autoriza, origen)
- `partidas` (fecha, hora, sala, jugador1, parejas1, jugador2, parejas2, ganador, origen)
- `admins` (correos con acceso al panel) y la función `es_admin()`
- Permisos: `anon` solo INSERT; `authenticated` SELECT y DELETE condicionados a `es_admin()`.

## 5. Opciones de traslado

**Opción A, la más corta: Supabase con cuenta del ITM.**
1. Crear una organización de Supabase con una cuenta institucional.
2. Transferir el proyecto `juego-itm` a esa organización (Supabase lo permite desde la configuración del proyecto) o crear uno nuevo y ejecutar `docs/schema.sql`.
3. Si es un proyecto nuevo, cambiar `SUPABASE_URL` y `SUPABASE_KEY` (llave publicable) en `src/src.html` y `src/admin_src.html`, y ejecutar `python build.py` dentro de `src/`.
4. Crear los usuarios del panel en Authentication > Users y registrar sus correos en `admins`.

**Opción B: servidores propios del ITM.**
Reemplazar Supabase por servicios propios:
- Un servidor WebSocket que reenvíe los mensajes de una sala a los demás miembros (equivalente a un canal broadcast), con detección de desconexión.
- Un endpoint REST para insertar registros y otro, autenticado, para listar y borrar.
En el código, los puntos a cambiar están en `abrirCanal()` y `enviar()` (tiempo real) y en `enviarPendientes()` (registros) de `src/src.html`, y en `todo()` y el borrado del panel en `src/admin_src.html`.

## 6. Protocolo entre celulares

Canal: `itm-sala-<código de 4 dígitos>`. Cada mensaje es `{t: tipo, p: datos}`.

| Tipo | Quién lo envía | Contenido |
|---|---|---|
| `hola` | Invitado, cada 1,5 s hasta recibir `inicio` | id y primer nombre |
| `llena` | Anfitrión | la sala ya tiene dos jugadores |
| `inicio` | Anfitrión | partida, mazo (16 ids), turno inicial, jugadores |
| `voltear` | Invitado | índice de la carta que tocó |
| `estado` | Anfitrión, tras cada cambio y cada 2 s | estado completo: ok, pts, turno, abiertas, ultima, restante, seq |
| `pide` | Invitado | pide el estado actual |
| `fin` | Anfitrión | puntajes finales |
| `revancha` | Invitado | pide otra partida |
| `bye` | Cualquiera | sale de la partida |

El anfitrión es la única fuente de verdad. El invitado dibuja solo lo que recibe en `estado`, que lleva un número de secuencia para descartar mensajes viejos.

## 7. Publicación

Cualquier hosting estático con HTTPS sirve. Copiar `index.html`, `admin/` y `fotos/` a la ruta elegida, por ejemplo `https://www.itm.edu.co/juego/`. El QR de la sala se genera con la dirección donde esté publicado el juego. El QR impreso del stand debe apuntar a la dirección definitiva.

## 8. Configuración editable

En `src/src.html`, bloque `CFG`: dirección y llave de Supabase, enlace a la página de aspirantes, duración de la partida (300 s) y número de parejas por partida (8). Los textos de las 12 razones están en `src/cartas_icon.js`.
