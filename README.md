# 12 razones para estudiar en el ITM: versión para celulares

Juego de memoria para dos personas, cada una en su celular, con tablero compartido en tiempo real.

Una persona toca "Crear partida" y le aparece un código de 4 números con un QR. La otra escanea el QR o escribe el código en "Unirme a una partida". Juegan por turnos en el mismo tablero de 16 cartas: en cada partida aparecen 8 de las 12 razones, elegidas al azar. Si haces pareja, sigues; si fallas, pasa el turno. Cuando el rival destapa una carta, tu celular la muestra en grande. La partida dura 5 minutos.

## Cómo funciona

- `index.html`: el juego completo.
- `fotos/`: las 12 fotos de las cartas en versión liviana (600 x 400).
- La sincronización entre celulares usa Supabase Realtime (proyecto `juego-itm`). Por ahí solo pasan el código de sala, las cartas, los turnos y el primer nombre de cada jugador. No se guarda nada.
- Las inscripciones (correo, nombre, autorización) y los resultados se envían a un flujo de Power Automate que escribe en un Excel de SharePoint del ITM. La dirección del flujo va en `ENDPOINT_INSCRIPCIONES`, dentro de `index.html`. Mientras esté vacía, cada celular guarda sus envíos y los manda cuando se configure.

## Probar en un solo computador

Abre `index.html?local=1` en dos pestañas del mismo navegador. En ese modo la sincronización va entre pestañas, sin internet.
