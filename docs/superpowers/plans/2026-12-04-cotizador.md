# Cotizador interactivo Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Un demo de cotizador de una sola pantalla, con resultado en vivo en pesos mexicanos, dentro de "Proyectos y demos", que termina en un mensaje de WhatsApp con el resumen.

**Architecture:** Un modelo puro en Dart (servicios, complejidad, extras, horas, tarifa) calcula precio y semanas. Una capa de textos ES/EN formatea cifras y arma el mensaje de WhatsApp. Un widget de una sola pantalla con un controlador sencillo une las dos y se registra como un segundo `DemoKind`.

**Tech Stack:** Flutter 3.29 web, Dart ^3.7, `flutter_test`. Sin paquetes nuevos.

**Spec:** `docs/superpowers/specs/2026-12-04-cotizador-design.md`

## Global Constraints

- Sin comentarios en el código.
- Dart ^3.7: no se permiten elementos de lista con `?x`; usa `if (x != null) x`.
- Animaciones solo en respuesta a la interacción del usuario; nada se mueve por sí solo.
- Estilo del portafolio: `context.palette`, `AppType`, `Layout`, `fluid`, `CursorTarget`; español e inglés completos, con acentos correctos.
- Tarifa de referencia `600` MXN por hora y `15` horas efectivas por semana, definidas en un solo lugar (`QuoteModel`).
- Precio redondeado a los $500 más cercanos hasta $20,000 y a los $1,000 más cercanos por encima. Tiempo = `ceil(horas × factor de urgencia ÷ 15)`, mínimo una semana.
- Urgencia: precio × 1.25 y tiempo × 0.7.
- El demo siempre avisa que es una estimación, no una cotización formal, y que no incluye IVA, dominio ni hosting.
- El resumen en pantalla y el mensaje de WhatsApp salen de las mismas cifras.
- No hacer commits: Adrián los pide aparte, con autoría suya y sin atribución a Claude. Dejar todo en el árbol de trabajo.
- Ejecutar `flutter` desde `D:\dev\personales\Portfolio`.

## Review Focus

- Cambiar de servicio con extras ya marcados que no aplican al nuevo servicio: se descartan, no se cobran. (Tarea 1)
- Urgencia sobre el rango más alto de un servicio: el mínimo nunca supera al máximo tras redondear. (Tarea 1)
- Cifras con miles (`$150,000`) y rangos de semanas con valores iguales (`2 semanas`, no `2 a 2`). (Tarea 2)
- Mensaje de WhatsApp sin extras y sin urgencia: no deja encabezados vacíos ni líneas sobrantes. (Tarea 2)
- Pantalla de 320 px de ancho: sin desbordes y con el botón de WhatsApp visible. (Tarea 3)
- Cambio de idioma con el demo abierto: cambian los textos y el mensaje, las cifras no. (Tarea 3)

---

## Estructura de archivos

- Crear `lib/demos/quote_model.dart`: tipos y cálculo, sin dependencias de Flutter.
- Crear `lib/demos/quote_strings.dart`: textos ES/EN, formato de cifras y mensaje de WhatsApp.
- Crear `lib/demos/quote_demo.dart`: `QuoteController`, `QuoteDemo` y `QuotePreview`.
- Modificar `lib/core/content.dart`, `lib/core/i18n.dart` y `lib/sections/projects_section.dart` para registrar el demo.
- Crear `test/quote_model_test.dart`, `test/quote_strings_test.dart`, `test/quote_demo_test.dart`; ampliar `test/strings_test.dart`.

---

### Task 1: Modelo de cálculo

**Files:**
- Create: `lib/demos/quote_model.dart`
- Test: `test/quote_model_test.dart`

**Interfaces:**
- Produces:
  - `enum QuoteService { landing, app, system, automation, optimization }`
  - `enum QuoteComplexity { simple, medium, complex }`
  - `enum QuoteExtra { customDesign, bilingual, adminPanel, integrations }`
  - `class QuoteSelection` con `const QuoteSelection({QuoteService service = QuoteService.landing, QuoteComplexity complexity = QuoteComplexity.medium, Set<QuoteExtra> extras = const {}, bool urgent = false})`, campos `final` con esos nombres y `QuoteSelection copyWith({QuoteService? service, QuoteComplexity? complexity, Set<QuoteExtra>? extras, bool? urgent})`. Si cambia `service` y no se pasa `extras`, las extras quedan filtradas a `QuoteModel.extrasFor(service)`.
  - `class QuoteResult` con `final int minHours, maxHours, minPrice, maxPrice, minWeeks, maxWeeks`.
  - `class QuoteModel` con `static const int hourlyRate = 600`, `static const int hoursPerWeek = 15`, `static List<QuoteExtra> extrasFor(QuoteService service)`, `static QuoteResult estimate(QuoteSelection selection, {int rate = hourlyRate})` y `static int roundPrice(double value)`.

Decisiones que fija este plan (el spec las deja al constructor):
- Horas por servicio (mínimo, máximo): landing 13/42, app 67/250, system 58/200, automation 17/83, optimization 13/67.
- Horas por extra: customDesign 10, bilingual 8, adminPanel 20, integrations 16.
- Extras por servicio: landing las cuatro; app las cuatro; system customDesign, bilingual, integrations; automation solo integrations; optimization ninguna.
- Franjas con `r = máximo − mínimo`: simple `mínimo` a `mínimo + 0.4 r`; medium `mínimo + 0.3 r` a `mínimo + 0.7 r`; complex `mínimo + 0.6 r` a `máximo`. Cada extremo se redondea al entero más cercano y después se le suman las horas de las extras.

- [ ] **Step 1: Escribir las pruebas que fallan** en `test/quote_model_test.dart`:
  - `'the default selection is a medium landing with its approved numbers'`: `estimate(const QuoteSelection())` da horas 22–33, precio 13000–20000, semanas 2–3.
  - `'simple landing'`: horas 13–25, precio 8000–15000, semanas 1–2.
  - `'bilingual extra on a medium landing'`: horas 30–41, precio 18000–25000, semanas 2–3.
  - `'urgent medium landing'`: precio 16500–25000, semanas 2–2.
  - `'simple starts at the service minimum and complex ends at its maximum for every service'`: para cada `QuoteService`, la franja `simple` empieza en el mínimo de horas del servicio y `complex` termina en el máximo.
  - `'approved price endpoints'`: `simple` del mínimo y `complex` del máximo producen 8000–25000 (landing), 40000–150000 (app), 35000–120000 (system), 10000–50000 (automation), 8000–40000 (optimization).
  - `'urgency raises the price and never lengthens the time for every service'`: con `medium`, `maxPrice` urgente > no urgente y `maxWeeks` urgente ≤ no urgente.
  - `'min never exceeds max'`: para todas las combinaciones de servicio × complejidad × urgencia con todas las extras aplicables, `minPrice <= maxPrice`, `minHours <= maxHours` y `minWeeks <= maxWeeks`.
  - `'extras only add'`: cada extra aplicable sube `minPrice` y `maxPrice` respecto de no tenerla.
  - `'extras that do not apply are ignored in the estimate'`: `estimate` con `QuoteSelection(service: QuoteService.optimization, extras: {QuoteExtra.adminPanel})` iguala al mismo sin extras.
  - `'changing the service drops extras that do not apply'` (Review Focus 1): `QuoteSelection(extras: {adminPanel, integrations}).copyWith(service: QuoteService.automation).extras == {QuoteExtra.integrations}`; y a `optimization` queda vacío.
  - `'rate scales prices and not weeks'`: con `rate: 1200`, semanas iguales y cada precio a no más de 1500 de dos veces el de `rate: 600` (el redondeo de cada lado aporta hasta 500 y 1000).
  - `'roundPrice'`: 7800→8000, 13200→13000, 19800→20000, 24600→25000, 20250→20000.
  - `'extrasFor'`: `optimization` vacío, `automation == [integrations]`, `landing` y `app` con las cuatro.

- [ ] **Step 2: Ejecutar para ver que fallan**

Run: `flutter test test/quote_model_test.dart`
Expected: FAIL por archivo `quote_model.dart` inexistente.

- [ ] **Step 3: Implementar `lib/demos/quote_model.dart`** con las firmas de Interfaces y las decisiones de arriba. La urgencia multiplica el precio por 1.25 y las semanas por 0.7 antes del `ceil`; el redondeo de precio se aplica al final, después de multiplicar por la tarifa y la urgencia. Las extras se filtran con `extrasFor` dentro de `estimate`. Los mapas de horas van como constantes del modelo.

- [ ] **Step 4: Ejecutar para ver que pasan**

Run: `flutter test test/quote_model_test.dart`
Expected: PASS, todas las pruebas.

---

### Task 2: Textos, formato y mensaje de WhatsApp

**Files:**
- Create: `lib/demos/quote_strings.dart`
- Test: `test/quote_strings_test.dart`

**Interfaces:**
- Consumes: `QuoteService`, `QuoteComplexity`, `QuoteExtra`, `QuoteSelection`, `QuoteResult` (Tarea 1); `AppScope` de `lib/core/app_controller.dart`.
- Produces: `class QuoteStrings` con `static const es`, `static const en`, `static QuoteStrings of(BuildContext context)` (mismo patrón que `CandleStrings.of`), y:
  - Textos de pantalla (`final String`): `title`, `subtitle`, `stepService`, `stepComplexity`, `stepExtras`, `urgentLabel`, `urgentHint`, `estimateLabel`, `timeLabel`, `disclaimer`, `noExtras`, `sendWhatsApp`, `summaryLabel`.
  - `String serviceName(QuoteService)`, `String serviceHint(QuoteService)`, `String complexityName(QuoteComplexity)`, `String complexityHint(QuoteComplexity)`, `String extraName(QuoteExtra)`.
  - `String money(int amount)` → `'$13,000'`, con coma de miles.
  - `String priceRange(int min, int max)` → `'$13,000 – $20,000 MXN'`.
  - `String weeksLabel(int min, int max)` → `'2 a 3 semanas'` / `'2 to 3 weeks'`; si `min == max`, `'2 semanas'` / `'2 weeks'`; con 1: `'1 semana'` / `'1 week'`.
  - `String whatsappMessage(QuoteSelection selection, QuoteResult result)`.

- [ ] **Step 1: Escribir las pruebas que fallan** en `test/quote_strings_test.dart`, parametrizadas sobre `es` y `en` como en `test/candle_strings_test.dart`:
  - `'every service, complexity and extra has a distinct, non-empty name'` y `'every hint is non-empty'`.
  - `'every screen text is non-empty'`: todos los `String` de pantalla.
  - `'money groups thousands'`: `money(1000) == r'$1,000'`, `money(150000) == r'$150,000'`, `money(500) == r'$500'`.
  - `'priceRange'`: `priceRange(13000, 20000) == r'$13,000 – $20,000 MXN'` en ambos idiomas.
  - `'weeksLabel'`: ES `weeksLabel(2, 3) == '2 a 3 semanas'`, `weeksLabel(2, 2) == '2 semanas'`, `weeksLabel(1, 1) == '1 semana'`; EN `'2 to 3 weeks'`, `'2 weeks'`, `'1 week'`.
  - `'the disclaimer says it is an estimate and what it excludes'`: ES contiene `'estimación'` e `'IVA'`; EN contiene `'estimate'` y `'VAT'`.
  - `'the whatsapp message carries the shown figures'`: para la selección por defecto, el mensaje contiene `serviceName(landing)`, `complexityName(medium)`, `priceRange(13000, 20000)` y `weeksLabel(2, 3)`, y los de ES y EN difieren.
  - `'the whatsapp message lists extras and urgency only when present'` (Review Focus 3): sin extras ni urgencia no contiene `noExtras` ni `urgentLabel`; con `{bilingual}` y `urgent: true` contiene `extraName(bilingual)` y `urgentLabel`. Ninguna línea del mensaje queda vacía al final ni termina en `:`.

- [ ] **Step 2: Ejecutar para ver que fallan**

Run: `flutter test test/quote_strings_test.dart`
Expected: FAIL por `quote_strings.dart` inexistente.

- [ ] **Step 3: Implementar `lib/demos/quote_strings.dart`** con las firmas de Interfaces. El mensaje es de varias líneas: saludo que menciona el portafolio, servicio y complejidad, línea de extras solo si hay, línea de urgencia solo si aplica, rango de precio, rango de semanas y cierre abierto para platicar el proyecto. Textos del `disclaimer`: estimación orientativa, no cotización formal, sin IVA, dominio ni hosting (ES e EN con "IVA"/"VAT").

- [ ] **Step 4: Ejecutar para ver que pasan**

Run: `flutter test test/quote_strings_test.dart`
Expected: PASS.

---

### Task 3: Pantalla del demo

**Files:**
- Create: `lib/demos/quote_demo.dart`
- Test: `test/quote_demo_test.dart`

**Interfaces:**
- Consumes: todo lo de las Tareas 1 y 2; `AppButton` de `lib/widgets/app_button.dart`; `CursorTarget` de `lib/widgets/cursor.dart`; `openWhatsApp` de `lib/core/links.dart`; `Layout`, `AppType`, `context.palette`.
- Produces:
  - `class QuoteController extends ChangeNotifier` con `QuoteSelection get selection`, `QuoteResult get result`, `void selectService(QuoteService)`, `void selectComplexity(QuoteComplexity)`, `void toggleExtra(QuoteExtra)`, `void setUrgent(bool)`.
  - `class QuoteDemo extends StatefulWidget` con `const QuoteDemo({super.key, this.onSend = openWhatsApp})` y `final Future<void> Function(String message) onSend`.
  - `class QuotePreview extends StatelessWidget` con `const QuotePreview({super.key})`.

Pantalla (del spec): a 700 px o más, dos columnas con opciones a la izquierda y tarjeta de resumen fija a la derecha; por debajo, opciones con desplazamiento y barra fija abajo con precio y botón. Orden de las opciones: servicio, complejidad, extras (solo `extrasFor`), urgencia. Valor inicial: `QuoteSelection()`. Al cambiar una opción, las cifras del resumen se animan con `TweenAnimationBuilder<double>` hacia el nuevo valor; sin interacción no hay movimiento. El resumen lleva `Semantics` con `priceRange` y `weeksLabel` finales. Encabezado con el mismo patrón que `CandlestickDemo` (título con `AppType.display`, margen derecho de 56 px para el botón de cerrar). La vista previa dibuja de forma estática una mini tarjeta con barras de precio, sin animaciones propias.

- [ ] **Step 1: Escribir las pruebas que fallan** en `test/quote_demo_test.dart`. Arnés: un helper que envuelve el widget en `AppScope(controller: appController, child: CursorScope(controller: CursorController(), child: MaterialApp(theme: AppTheme.build(Brightness.light), home: Scaffold(body: child))))`, fija `tester.view.physicalSize` y `devicePixelRatio = 1`, y los restaura con `addTearDown(tester.view.reset)`.
  - Pruebas de controlador (sin widgets):
    - `'the controller starts on the default selection'`.
    - `'toggling an extra notifies and changes the result'`.
    - `'changing the service prunes extras that do not apply and notifies once'` (Review Focus 1).
  - Pruebas de widgets:
    - `'renders at 320x568 without overflow and shows the whatsapp button'` (Review Focus 5): `tester.takeException()` es nulo y existe `find.text(QuoteStrings.es.sendWhatsApp)`.
    - `'renders at 1000x700 with the summary beside the options'`: sin excepciones y el resumen y el botón están en pantalla.
    - `'the summary starts with the default range'`: tras `pumpAndSettle`, `find.text(QuoteStrings.es.priceRange(13000, 20000))`.
    - `'tapping a complexity updates the shown range'`: al tocar `complexityName(complex)` el resumen muestra `priceRange(18000, 25000)` tras `pumpAndSettle`.
    - `'tapping the button sends the message with the shown figures'`: con un `onSend` que guarda el texto, el mensaje contiene el `priceRange` visible.
    - `'switching the language keeps the figures and changes the texts'` (Review Focus 6): tras `appController.toggleLocale()` y `pumpAndSettle`, aparece `QuoteStrings.en.sendWhatsApp`, el `priceRange` es el mismo y ya no aparece el texto en español.
    - `'extras for the chosen service only'`: con `QuoteService.optimization` seleccionado no aparece ningún `extraName`.

- [ ] **Step 2: Ejecutar para ver que fallan**

Run: `flutter test test/quote_demo_test.dart`
Expected: FAIL por `quote_demo.dart` inexistente.

- [ ] **Step 3: Implementar `QuoteController`** con las firmas de Interfaces; `selectService` usa `copyWith(service:)` para que el filtrado de extras salga del modelo.

- [ ] **Step 4: Implementar `QuoteDemo` y `QuotePreview`** según la descripción de pantalla de arriba.

- [ ] **Step 5: Ejecutar para ver que pasan**

Run: `flutter test test/quote_demo_test.dart`
Expected: PASS, sin excepciones de layout.

---

### Task 4: Registro del demo

**Files:**
- Modify: `lib/core/content.dart:27` (`enum DemoKind { candlestick }`)
- Modify: `lib/core/i18n.dart` (listas `demos` en `Strings.es` y `Strings.en`, junto a las líneas ~274 y ~427)
- Modify: `lib/sections/projects_section.dart` (vista previa en `_DemoRowState.build`, línea ~121; `switch` de `_DemoDialog.build`, línea ~299)
- Test: `test/strings_test.dart`

**Interfaces:**
- Consumes: `QuoteDemo`, `QuotePreview` (Tarea 3).
- Produces: `DemoKind.quote`; una segunda entrada en `demos` de ambos idiomas.

Entradas nuevas de `DemoData`:
- ES: título `'Cotizador interactivo'`, categoría `'Herramienta interactiva'`, año `'2026'`, tags `['Flutter', 'Dart', 'WhatsApp']`, descripción de una o dos frases sobre elegir servicio, complejidad y extras, ver el rango en pesos y el tiempo en vivo y enviarlo por WhatsApp.
- EN: título `'Interactive quote calculator'`, categoría `'Interactive tool'`, mismo año y tags, descripción equivalente.

- [ ] **Step 1: Escribir la prueba que falla** en `test/strings_test.dart`: `'every demo kind has an entry in both languages with different titles'`: para cada `DemoKind.values`, existe exactamente un `DemoData` con ese `kind` en `Strings.es.demos` y en `Strings.en.demos`, y los títulos en ES y EN difieren.

- [ ] **Step 2: Ejecutar para ver que falla**

Run: `flutter test test/strings_test.dart`
Expected: FAIL; `DemoKind.quote` no existe.

- [ ] **Step 3: Registrar el demo.** Añadir `quote` a `DemoKind` y las dos entradas de `demos`. En `projects_section.dart`, sustituir `const CandlePreview()` por un `switch` sobre `demo.kind` que devuelva `CandlePreview()` o `QuotePreview()`, y añadir el caso `DemoKind.quote: body = const QuoteDemo();` al `switch` del diálogo. Importar `../demos/quote_demo.dart`.

- [ ] **Step 4: Ejecutar para ver que pasa**

Run: `flutter test`
Expected: PASS, toda la suite.

---

### Task 5: Verificación completa

**Files:** ninguno nuevo.

- [ ] **Step 1: Análisis y pruebas**

Run: `flutter analyze` y luego `flutter test`
Expected: `No issues found!` y todas las pruebas pasan.

- [ ] **Step 2: Build de producción**

Run: `flutter build web --release`
Expected: termina sin errores.

- [ ] **Step 3: Verificar en el navegador** con el servidor `portfolio-web` (puerto 8080, sin caché: desregistrar el service worker y recargar). En escritorio: abrir el demo desde Proyectos, comprobar que los números se mueven al cambiar servicio, complejidad, extras y urgencia, y que el botón de WhatsApp está visible. En móvil (preset mobile, 375 px): la barra fija abajo muestra precio y botón sin tapar las opciones. Con el cursor personalizado: el anillo se oculta mientras el demo está abierto y vuelve al cerrar. Restaurar el viewport (`desktop`, esquema claro) al terminar.
Expected: sin errores en consola y sin desbordes visibles.

- [ ] **Step 4: Dejar el árbol de trabajo sin commit** y reportar a Adrián qué se verificó y qué no (idioma inglés solo por pruebas; sin teléfono real).

---

## Autorrevisión

- **Cobertura del spec:** metas (rango en vivo, mensaje coherente, tarifa única, ES/EN) → Tareas 1–3; no metas respetadas (sin backend ni PDF); avisos fijos → Tarea 2; pantalla de dos columnas y barra móvil → Tarea 3; registro y vista previa → Tarea 4; pruebas listadas en el spec → Tareas 1–3.
- **Consistencia de tipos:** `QuoteSelection`, `QuoteResult`, `QuoteModel.estimate`, `QuoteStrings.priceRange/weeksLabel/whatsappMessage` y `QuoteController` se usan con las mismas firmas en todas las tareas.
- **Proporción:** el plan fija solo valores, firmas y pruebas; los cuerpos los escribe quien implemente.
