import 'package:flutter/widgets.dart';

import 'app_controller.dart';
import 'content.dart';

class Strings {
  const Strings({
    required this.navProjects,
    required this.navServices,
    required this.navProcess,
    required this.navAbout,
    required this.navContact,
    required this.navCta,
    required this.menu,
    required this.close,
    required this.toggleTheme,
    required this.toggleLanguage,
    required this.languageCode,
    required this.available,
    required this.role,
    required this.location,
    required this.viewWork,
    required this.viewServices,
    required this.letsTalk,
    required this.scroll,
    required this.localTime,
    required this.projectsTitle,
    required this.servicesTitle,
    required this.processTitle,
    required this.aboutTitle,
    required this.testimonialsTitle,
    required this.steps,
    required this.services,
    required this.aboutHeadline,
    required this.aboutParagraph1,
    required this.aboutParagraph2,
    required this.manifestoText,
    required this.statCoding,
    required this.statProjects,
    required this.statResponse,
    required this.statLanguages,
    required this.heroLine1,
    required this.heroLine1Outline,
    required this.heroLine2Start,
    required this.heroLine2End,
    required this.heroLine3,
    required this.heroIntro,
    required this.credentials,
    required this.credentialInProgress,
    required this.credentialsTitle,
    required this.credentialDegree,
    required this.credentialCertificate,
    required this.credentialView,
    required this.otherCourses,
    required this.credentialId,
    required this.contactTitle,
    required this.stackTitle,
    required this.aiName,
    required this.openDemo,
    required this.projectsIntro,
    required this.demos,
    required this.cursorView,
    required this.previous,
    required this.next,
    required this.contactHeadline,
    required this.responseTime,
    required this.whatsapp,
    required this.emailDirect,
    required this.followMe,
    required this.backToTop,
    required this.rights,
    required this.loading,
    required this.whatsappMessage,
    required this.mailSubject,
    required this.manifestoLabel,
    required this.bandText,
  });

  final String navProjects;
  final String navServices;
  final String navProcess;
  final String navAbout;
  final String navContact;
  final String navCta;
  final String menu;
  final String close;
  final String toggleTheme;
  final String toggleLanguage;
  final String languageCode;
  final String available;
  final String role;
  final String location;
  final String viewWork;
  final String viewServices;
  final String letsTalk;
  final String scroll;
  final String localTime;
  final String projectsTitle;
  final String servicesTitle;
  final String processTitle;
  final String aboutTitle;
  final String testimonialsTitle;
  final List<StepData> steps;
  final List<ServiceData> services;
  final String aboutHeadline;
  final String aboutParagraph1;
  final String aboutParagraph2;
  final String manifestoText;
  final String statCoding;
  final String statProjects;
  final String statResponse;
  final String statLanguages;
  final String heroLine1;
  final String heroLine1Outline;
  final String heroLine2Start;
  final String heroLine2End;
  final String heroLine3;
  final String heroIntro;
  final List<CredentialData> credentials;
  final String credentialInProgress;
  final String credentialsTitle;
  final String credentialDegree;
  final String credentialCertificate;
  final String credentialView;
  final String otherCourses;
  final String credentialId;
  final String contactTitle;
  final String stackTitle;
  final String aiName;
  final String openDemo;
  final String projectsIntro;
  final List<DemoData> demos;
  final String cursorView;
  final String previous;
  final String next;
  final String contactHeadline;
  final String responseTime;
  final String whatsapp;
  final String emailDirect;
  final String followMe;
  final String backToTop;
  final String rights;
  final String loading;
  final String whatsappMessage;
  final String mailSubject;
  final String manifestoLabel;
  final String bandText;

  static const es = Strings(
    navProjects: 'Proyectos',
    navServices: 'Servicios',
    navProcess: 'Proceso',
    navAbout: 'Sobre mí',
    navContact: 'Contacto',
    navCta: 'Hablemos',
    menu: 'Menú',
    close: 'Cerrar',
    toggleTheme: 'Cambiar tema',
    toggleLanguage: 'Cambiar idioma',
    languageCode: 'ES',
    available: 'Disponible para nuevos proyectos',
    role: 'Ingeniero de software · Front-end y full-stack',
    location: 'Nayarit, México',
    viewWork: 'Ver proyectos',
    viewServices: 'Ver servicios',
    letsTalk: 'Hablemos',
    scroll: 'Desplázate',
    localTime: 'Hora local',
    projectsTitle: 'Proyectos y demos',
    servicesTitle: 'Servicios',
    processTitle: 'Cómo trabajo',
    aboutTitle: 'Sobre mí',
    testimonialsTitle: 'Lo que dicen',
    steps: [
      StepData(
        title: 'Entender',
        description:
            'Una llamada inicial sin costo para entender tu negocio, el problema y qué significa el éxito para ti.',
      ),
      StepData(
        title: 'Planear',
        description:
            'Defino alcance, etapas y tiempos para que sepas qué recibes y cuándo. La primera entrega llega en 1 a 2 semanas.',
      ),
      StepData(
        title: 'Construir',
        description:
            'Entregas por etapas, con pruebas constantes y confirmación de cambios en cada una. Comunicación por WhatsApp y videollamadas.',
      ),
      StepData(
        title: 'Entregar',
        description:
            'Entrega final y documentación. Después te acompaño 2 meses: corrijo errores y hago ajustes menores sin costo. Nuevas funciones o cambios mayores se cotizan aparte.',
      ),
    ],
    services: [
      ServiceData(
        title: 'Landing pages y sitios web',
        description:
            'Páginas con diseño propio, animaciones cuidadas y carga rápida, pensadas para presentar tu negocio y convertir visitas en clientes.',
      ),
      ServiceData(
        title: 'Apps móviles y web',
        description:
            'Interfaces cuidadas en Flutter y React, pensadas para que tus usuarios entiendan y usen tu producto sin fricción.',
      ),
      ServiceData(
        title: 'Sistemas a la medida',
        description:
            'Paneles, sistemas internos y backends con Python, Node y Firebase, hechos a la medida de cómo trabaja tu negocio.',
      ),
      ServiceData(
        title: 'Automatización e IA',
        description:
            'Automatizo tareas repetitivas y sumo IA a tus herramientas con Python y APIs, para que tu equipo se enfoque en lo importante.',
      ),
      ServiceData(
        title: 'Optimización de software',
        description:
            'Reviso y mejoro aplicaciones existentes para que sean más rápidas, estables y fáciles de mantener.',
      ),
    ],
    aboutHeadline: 'Software que se ve bien y es útil de verdad',
    aboutParagraph1:
        'Soy ingeniero de software con 6 años de experiencia, 4 de ellos en empresas y el resto en proyectos propios y freelance. Prefiero el front-end, pero me muevo en todo el stack: he construido sistemas de asistencia y administración de recursos, una app móvil de compras y logros para clientes, optimizaciones de software de escritorio para negocios locales y franquicias, y una plataforma de inversión con gráfica de velas y reconocimiento de patrones con IA.',
    aboutParagraph2:
        'Trabajo con mucha atención al detalle, comunicación constante y entregas por etapas, con confirmaciones de cambios y pruebas continuas para que no haya sorpresas. Trabajo desde casa en Nayarit, México, con equipos de LATAM y EE. UU., en español e inglés.',
    manifestoText:
        'Me gusta construir cosas que funcionan bien y se ven mejor. No vendo código: construyo lo que tu negocio necesita para destacar.',
    statCoding: 'Años programando',
    statProjects: 'Proyectos',
    statResponse: 'Tiempo de respuesta',
    statLanguages: 'Idiomas de trabajo',
    heroLine1: 'Webs y',
    heroLine1Outline: 'apps',
    heroLine2Start: 'con',
    heroLine2End: 'carácter',
    heroLine3: 'propio',
    heroIntro:
        'Creo landing pages, apps y sistemas para startups y negocios que quieren destacar. Me enfoco en el front-end y el detalle visual, y automatizo lo que haga falta para que todo funcione mejor.',
    credentials: [
      CredentialData(
        title: 'Ingeniería en Desarrollo de Software',
        issuer: 'Centro de Enseñanza Técnica Industrial (CETI) · Guadalajara, México',
        year: '2021',
        kind: CredentialKind.degree,
      ),
      CredentialData(
        title: 'Profesional Técnico Bachiller en Informática',
        issuer: 'Colegio Nacional de Educación Profesional Técnica (Conalep)',
        year: '2016',
        kind: CredentialKind.degree,
      ),
      CredentialData(
        title: 'Python para la ciencia de datos y la inteligencia artificial',
        issuer: 'IBM · Coursera',
        year: '',
        kind: CredentialKind.inProgress,
      ),
    ],
    credentialInProgress: 'En curso',
    credentialsTitle: 'Formación y certificados',
    credentialDegree: 'Título',
    credentialCertificate: 'Certificado',
    credentialView: 'Ver credencial',
    otherCourses: 'Otros cursos',
    credentialId: 'ID',
    contactTitle: 'Contacto',
    stackTitle: 'Tecnologías',
    aiName: 'IA',
    openDemo: 'Abrir demo',
    projectsIntro:
        'Mis proyectos para clientes son privados, así que preparé estas demos para mostrar cómo diseño, programo y cuido el detalle.',
    demos: [
      DemoData(
        kind: DemoKind.landings,
        title: 'Landing pages para negocios locales',
        category: 'Sitios web',
        year: '2026',
        tags: ['HTML', 'CSS', 'JavaScript', 'Landing pages'],
        description:
            'Cuatro sitios completos para un restaurante, una florería, un estudio fotográfico y un nutriólogo, cada uno con su propio diseño y animaciones ligadas al scroll. Elige uno y visítalo en otra pestaña.',
      ),
      DemoData(
        kind: DemoKind.candlestick,
        title: 'Gráfica de velas con patrones',
        category: 'Visualización de datos',
        year: '2024',
        tags: ['Flutter', 'Dart', 'CustomPainter'],
        description:
            'Una gráfica financiera interactiva dibujada a mano: zoom, desplazamiento, lectura de cada vela y detección automática de martillos, envolventes y dojis. Corre completa en el navegador, con datos simulados.',
      ),
      DemoData(
        kind: DemoKind.attendance,
        title: 'Panel de asistencia y personal',
        category: 'Sistema administrativo',
        year: '2023',
        tags: ['Flutter', 'Dart', 'Roles', 'Reportes'],
        description:
            'Un panel de entradas, retardos y faltas con tres roles: el administrador ve a todo el personal, el supervisor a su equipo y cada empleado su historial. Calendario de calor, filtros, ficha por persona y exportación a CSV.',
      ),
      DemoData(
        kind: DemoKind.quote,
        title: 'Cotizador interactivo',
        category: 'Herramienta interactiva',
        year: '2026',
        tags: ['Flutter', 'Dart', 'WhatsApp'],
        description:
            'Elige el servicio, la complejidad y los extras, y mira en vivo un rango de precio en pesos y el tiempo estimado. Al terminar, envías el resumen por WhatsApp con un clic.',
      ),
    ],
    cursorView: 'Probar',
    previous: 'Anterior',
    next: 'Siguiente',
    contactHeadline: 'Cuéntame qué quieres crear.',
    responseTime: 'Respondo en menos de 24 horas.',
    whatsapp: 'Escribir por WhatsApp',
    emailDirect: 'O escríbeme directo',
    followMe: 'Sígueme',
    backToTop: 'Volver arriba',
    rights: 'Todos los derechos reservados',
    loading: 'Cargando',
    whatsappMessage: 'Hola, vi tu portafolio y me gustaría hablar sobre un proyecto.',
    mailSubject: 'Nuevo proyecto desde el portafolio',
    manifestoLabel: 'Manifiesto',
    bandText: 'Construyamos algo juntos',
  );

  static const en = Strings(
    navProjects: 'Work',
    navServices: 'Services',
    navProcess: 'Process',
    navAbout: 'About',
    navContact: 'Contact',
    navCta: "Let's talk",
    menu: 'Menu',
    close: 'Close',
    toggleTheme: 'Toggle theme',
    toggleLanguage: 'Change language',
    languageCode: 'EN',
    available: 'Available for new projects',
    role: 'Software engineer · Front-end & full-stack',
    location: 'Nayarit, Mexico',
    viewWork: 'View work',
    viewServices: 'View services',
    letsTalk: "Let's talk",
    scroll: 'Scroll',
    localTime: 'Local time',
    projectsTitle: 'Work & demos',
    servicesTitle: 'Services',
    processTitle: 'How I work',
    aboutTitle: 'About me',
    testimonialsTitle: 'Kind words',
    steps: [
      StepData(
        title: 'Understand',
        description:
            'A free kickoff call to understand your business, the problem and what success means to you.',
      ),
      StepData(
        title: 'Plan',
        description:
            'I define scope, stages and timelines so you know what you get and when. The first delivery arrives in 1 to 2 weeks.',
      ),
      StepData(
        title: 'Build',
        description:
            'Staged deliveries with constant testing and change confirmation at each one. Communication over WhatsApp and video calls.',
      ),
      StepData(
        title: 'Deliver',
        description:
            'Final delivery and documentation. After that I stay with you for 2 months: I fix bugs and make minor adjustments at no cost. New features or larger changes are quoted separately.',
      ),
    ],
    services: [
      ServiceData(
        title: 'Landing pages & websites',
        description:
            'Pages with their own design, polished animations and fast loading, built to present your business and turn visitors into customers.',
      ),
      ServiceData(
        title: 'Mobile & web apps',
        description:
            'Polished interfaces in Flutter and React, designed so your users understand and use your product without friction.',
      ),
      ServiceData(
        title: 'Custom systems',
        description:
            'Dashboards, internal systems and backends with Python, Node and Firebase, built around how your business works.',
      ),
      ServiceData(
        title: 'Automation & AI',
        description:
            'I automate repetitive tasks and add AI to your tools with Python and APIs, so your team can focus on what matters.',
      ),
      ServiceData(
        title: 'Software optimization',
        description:
            'I review and improve existing applications so they are faster, more stable and easier to maintain.',
      ),
    ],
    aboutHeadline: 'Software that looks good and is genuinely useful',
    aboutParagraph1:
        "I'm a software engineer with 6 years of experience, 4 of them in companies and the rest on personal and freelance projects. I prefer front-end, but I move across the whole stack: I've built attendance and resource management systems, a mobile app for customer purchases and achievements, desktop software optimizations for local businesses and franchises, and an investment platform with candlestick charts and AI-assisted pattern recognition.",
    aboutParagraph2:
        'I work with close attention to detail, constant communication and staged deliveries, with change confirmations and ongoing testing so there are no surprises. I work from home in Nayarit, Mexico, with teams across LATAM and the US, in Spanish and English.',
    manifestoText:
        "I like building things that work well and look better. I don't sell code: I build what your business needs to stand out.",
    statCoding: 'Years coding',
    statProjects: 'Projects',
    statResponse: 'Response time',
    statLanguages: 'Working languages',
    heroLine1: 'Web &',
    heroLine1Outline: 'apps',
    heroLine2Start: 'with',
    heroLine2End: 'real',
    heroLine3: 'character',
    heroIntro:
        'I build landing pages, apps and systems for startups and businesses that want to stand out. I focus on front-end and visual detail, and automate whatever it takes to make it all work better.',
    credentials: [
      CredentialData(
        title: 'Software Development Engineering',
        issuer: 'Centro de Enseñanza Técnica Industrial (CETI) · Guadalajara, Mexico',
        year: '2021',
        kind: CredentialKind.degree,
      ),
      CredentialData(
        title: 'Technical Baccalaureate in Computer Science',
        issuer: 'National College of Technical Professional Education (Conalep)',
        year: '2016',
        kind: CredentialKind.degree,
      ),
      CredentialData(
        title: 'Python for Data Science, AI & Development',
        issuer: 'IBM · Coursera',
        year: '',
        kind: CredentialKind.inProgress,
      ),
    ],
    credentialInProgress: 'In progress',
    credentialsTitle: 'Education & certificates',
    credentialDegree: 'Degree',
    credentialCertificate: 'Certificate',
    credentialView: 'View credential',
    otherCourses: 'Other courses',
    credentialId: 'ID',
    contactTitle: 'Contact',
    stackTitle: 'Technologies',
    aiName: 'AI',
    openDemo: 'Open demo',
    projectsIntro:
        'My client projects are private, so I built these demos to show how I design, build and care about the details.',
    demos: [
      DemoData(
        kind: DemoKind.landings,
        title: 'Landing pages for local businesses',
        category: 'Websites',
        year: '2026',
        tags: ['HTML', 'CSS', 'JavaScript', 'Landing pages'],
        description:
            'Four complete sites for a restaurant, a florist, a photography studio and a nutritionist, each with its own design and scroll-driven animation. Pick one and visit it in a new tab.',
      ),
      DemoData(
        kind: DemoKind.candlestick,
        title: 'Candlestick chart with patterns',
        category: 'Data visualization',
        year: '2024',
        tags: ['Flutter', 'Dart', 'CustomPainter'],
        description:
            'An interactive financial chart drawn by hand: zoom, panning, a readout for every candle and automatic detection of hammers, engulfing patterns and dojis. It runs entirely in the browser, with simulated data.',
      ),
      DemoData(
        kind: DemoKind.attendance,
        title: 'Attendance and staff dashboard',
        category: 'Admin system',
        year: '2023',
        tags: ['Flutter', 'Dart', 'Roles', 'Reports'],
        description:
            'A dashboard for check-ins, late arrivals and absences with three roles: admins see all staff, supervisors see their team and each employee sees their own history. Heat-map calendar, filters, a profile per person and CSV export.',
      ),
      DemoData(
        kind: DemoKind.quote,
        title: 'Interactive quote calculator',
        category: 'Interactive tool',
        year: '2026',
        tags: ['Flutter', 'Dart', 'WhatsApp'],
        description:
            'Pick the service, the complexity and the extras, and watch a price range in US dollars and the estimated time update live. When you are done, send the summary on WhatsApp in one click.',
      ),
    ],
    cursorView: 'Try',
    previous: 'Previous',
    next: 'Next',
    contactHeadline: 'Tell me what you want to create.',
    responseTime: 'I reply within 24 hours.',
    whatsapp: 'Message on WhatsApp',
    emailDirect: 'Or write to me directly',
    followMe: 'Follow',
    backToTop: 'Back to top',
    rights: 'All rights reserved',
    loading: 'Loading',
    whatsappMessage: 'Hi, I saw your portfolio and would like to talk about a project.',
    mailSubject: 'New project from the portfolio',
    manifestoLabel: 'Manifesto',
    bandText: "Let's build something together",
  );

  static Strings of(BuildContext context) {
    return AppScope.of(context).isEnglish ? en : es;
  }
}
