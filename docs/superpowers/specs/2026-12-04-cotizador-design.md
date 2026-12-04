# Cotizador interactivo — diseño

## Intención

Un demo dentro de "Proyectos y demos" que sirve para dos cosas: atraer contactos y mostrar que Adrián entiende cómo se arma un proyecto. El cliente elige qué necesita, ve en vivo un rango de precio y de tiempo, y con un botón le escribe por WhatsApp con el resumen ya armado.

Es el segundo proyecto de la lista acordada, después de la gráfica de velas.

## Metas

- Que un cliente potencial llegue a un número orientativo en menos de un minuto, sin escribir nada.
- Que el número se mueva en vivo al marcar opciones, porque ver el efecto de cada decisión es lo que hace atractivo el demo.
- Que el mensaje de WhatsApp lleve exactamente lo que el cliente ve en pantalla.
- Que los precios salgan de un solo número (la tarifa por hora), para poder ajustarlos sin reescribir tablas.
- Español e inglés completos, como el resto del sitio.

## No metas

- No hay backend, ni guardado de datos, ni analítica, ni envío de correos.
- No genera PDF ni cotización formal.
- No es un cuestionario por pasos: es una sola pantalla.
- No hay moneda alternativa: todo en pesos mexicanos.

## Anti-metas (fallaría aunque funcione)

- Que parezca una oferta vinculante. Siempre debe decir que es una estimación y no una cotización formal.
- Que el resumen de la pantalla y el mensaje de WhatsApp muestren números distintos.
- Que el rango sea tan ancho que no diga nada, o tan angosto que comprometa.
- Que en móvil el resultado quede fuera de vista mientras se eligen opciones.

## Restricciones

- Flutter web con el estilo del portafolio: claro, verde azulado, minimalista. Animaciones solo en respuesta a la interacción del usuario.
- Sin comentarios en el código.
- Se abre en el mismo diálogo que la gráfica de velas, y respeta el ocultamiento del cursor personalizado mientras está abierto.
- El mensaje de WhatsApp usa el `openWhatsApp` que ya existe en `lib/core/links.dart`.
- Los textos de duración deben ser coherentes con la sección "Cómo trabajo": primera entrega en 1 a 2 semanas y 2 meses de soporte.

## Enfoques considerados

1. **Tabla fija de precios por combinación.** Es lo más simple, pero cualquier cambio de tarifa obliga a reescribir todo y es fácil que queden incoherencias entre combinaciones.
2. **Modelo basado en horas.** Cada servicio y cada extra tienen horas estimadas; el precio sale de horas por tarifa y el tiempo de entrega sale de las mismas horas. Un solo número controla todo.
3. **Cuestionario de varias pantallas.** Puede ir sobre cualquiera de los dos modelos. Se siente guiado, pero el cliente no ve el efecto de cada elección y en móvil se pierde la gracia del número moviéndose.

**Elegido (por Adrián):** el modelo basado en horas (2), presentado en una sola pantalla con resultado en vivo.

## Decisiones tomadas por Adrián

- Mostrar rangos, no precios exactos, con su tarifa real y en pesos mexicanos.
- Los rangos base de la tabla de abajo están aprobados.
- Pantalla única con resultado en vivo.

## Modelo de cálculo

Tarifa de referencia: **$600 MXN por hora** (decisión mía, para que la tabla aprobada salga de una sola cifra; se cambia en un solo lugar). Productividad de calendario: **15 horas efectivas por semana** (decisión mía). Con ese valor los plazos salen de las horas y quedan cerca de la columna de tiempo de la tabla, no idénticos: app 5 – 17 semanas, sistema 4 – 14, automatización 2 – 6, optimización 1 – 5, landing 1 – 3. Los montos sí coinciden con la tabla aprobada.

Rangos base por servicio, aprobados por Adrián. Las horas son las que producen esos montos a $600 por hora.

| Servicio | Horas | Rango en pesos | Tiempo |
|---|---|---|---|
| Landing o sitio web | 13 – 42 | $8,000 – $25,000 | 1 – 3 semanas |
| App móvil o web | 67 – 250 | $40,000 – $150,000 | 6 – 16 semanas |
| Sistema a la medida | 58 – 200 | $35,000 – $120,000 | 5 – 14 semanas |
| Automatización e IA | 17 – 83 | $10,000 – $50,000 | 1 – 5 semanas |
| Optimización de software | 13 – 67 | $8,000 – $40,000 | 1 – 4 semanas |

**Complejidad.** Cada nivel toma una franja del rango del servicio, con `r = máximo − mínimo`:

- Sencillo: de `mínimo` a `mínimo + 0.4 r`.
- Medio: de `mínimo + 0.3 r` a `mínimo + 0.7 r`.
- Complejo: de `mínimo + 0.6 r` a `máximo`.

**Extras.** Cada extra suma horas fijas a ambos extremos de la franja. Ejemplos de partida: diseño totalmente a la medida, dos idiomas, panel de administración, pagos o integraciones con terceros. Cada servicio muestra solo los extras que tienen sentido para él.

**Urgencia.** Es una opción aparte: suma 25 % al precio y reduce el tiempo en 30 %.

**Resultados.**
- Precio = horas × tarifa, redondeado a los $500 más cercanos hasta $20,000 y a los $1,000 más cercanos por encima.
- Tiempo = horas ÷ 15, redondeado hacia arriba, con mínimo de una semana, mostrado como rango de semanas.
- Avisos fijos bajo el resultado: es una estimación y no una cotización formal; no incluye IVA, dominio ni hosting (decisión mía, a confirmar).

## Pantalla

Una sola pantalla dentro del diálogo, con el estilo del portafolio.

- **Escritorio (700 px o más):** dos columnas. A la izquierda, las opciones en orden: servicio, complejidad, extras, urgencia. A la derecha, una tarjeta de resumen que se queda fija con el rango de precio, el rango de semanas, los avisos y el botón de WhatsApp.
- **Móvil:** las opciones ocupan la pantalla con desplazamiento, y el resumen queda como barra fija abajo con el precio y el botón.
- **Interacción:** al cambiar una opción, los números del resumen se animan hacia el nuevo valor. No hay ninguna animación sin interacción.
- **Valor inicial:** servicio "Landing o sitio web", complejidad "Medio", sin extras, de modo que nunca se ve un resumen vacío.
- **Accesibilidad:** las opciones son botones con etiqueta; el resumen tiene una descripción para lectores de pantalla que se actualiza con el resultado.

## Mensaje de WhatsApp

Una sola función arma el texto en español o inglés según el idioma activo, con servicio, complejidad, extras, urgencia si aplica, rango en pesos y rango en semanas, más una frase abierta para platicar el proyecto. Esa misma función es la que usa el resumen en pantalla para sus cifras, de modo que no puedan diferir.

## Piezas

- Lógica pura y sin dependencias de Flutter: servicios, extras, complejidad y cálculo.
- Textos en español e inglés, con el mismo patrón de los textos de la gráfica de velas.
- La pantalla del demo.
- Una vista previa para la tarjeta del proyecto, siguiendo el patrón de la vista previa de la gráfica.
- Registro del demo: nuevo tipo de demo, entrada en español e inglés en la lista de demos, y el caso correspondiente en el diálogo de demos.

## Pruebas

- Cada servicio: el rango sencillo queda dentro del rango del servicio; medio y complejo también; los límites de los tres niveles coinciden con los del servicio.
- Los extras suben el precio y el tiempo, nunca los bajan.
- La urgencia sube el precio y baja el tiempo.
- Redondeos en los dos tramos ($500 y $1,000) y mínimo de una semana.
- Cambiar la tarifa por hora cambia todos los precios en proporción y no cambia los tiempos.
- El mensaje de WhatsApp contiene las mismas cifras que el resumen, en ambos idiomas.
- Todos los textos existen y no están vacíos en ambos idiomas.

## Queda a criterio del constructor

- Los valores exactos de horas por extra y qué extras aplican a cada servicio, dentro de lo descrito.
- El diseño de la vista previa de la tarjeta.
- La redacción exacta de los textos, cuidando el tono del resto del sitio.
- El detalle visual del resumen y de la barra móvil.

## Dólares en inglés

Cuando el sitio está en inglés, el cotizador estima en dólares estadounidenses; en español sigue en pesos mexicanos.

- Las horas, las franjas de complejidad, las extras, la urgencia y los plazos son los mismos en las dos monedas. Solo cambian la tarifa y el redondeo.
- Tarifa en dólares: **$85 por hora**, cercana a la mediana citada para freelancers web en EE. UU. (entre $75 y $85; nivel medio entre $60 y $130). Decisión mía, basada en guías de tarifas que no revelan su metodología.
- Redondeo en dólares: a los $100 más cercanos hasta $10,000 y a los $500 más cercanos por encima.
- Rangos resultantes (sencillo mínimo a complejo máximo): landing $1,100 – $3,600; app $5,700 – $21,500; sistema $4,900 – $17,000; automatización $1,400 – $7,100; optimización $1,100 – $5,700.
- El aviso en inglés dice "taxes" en lugar de IVA. El mensaje de WhatsApp y el resumen muestran `USD` y nunca `MXN` en inglés.
- No hay conversión entre monedas: cada moneda parte de su propia tarifa, así que el cliente de EE. UU. ve cerca de 2.8 veces el precio en pesos por la misma cantidad de trabajo.
