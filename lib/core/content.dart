class SiteConfig {
  static const name = 'Adrián Trillo';
  static const wordmark = 'adrianmt.dev';
  static const email = 'rodolfoadrianmunoz@gmail.com';
  static const whatsappNumber = '523111321775';
  static const linkedin = 'https://www.linkedin.com/in/rodolfo-adrian-munoz-trillo';
  static const github = 'https://github.com/codebyAdrianMT';
  static const showProjects = false;
  static const showTestimonials = false;

  static String sectionIndex(int number) {
    final shifted = (showProjects || number < 2) ? number : number - 1;
    return shifted.toString().padLeft(2, '0');
  }
}

class Lorem {
  static const title = 'Lorem ipsum dolor sit amet';
  static const sentence =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore.';
  static const paragraph =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.';
  static const manifesto =
      'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris.';
  static const long =
      'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.';
}

class Media {
  static String _photo(String seed, int width, int height) {
    return 'https://picsum.photos/seed/$seed/$width/$height';
  }

  static const about = 'assets/images/about.jpg';

  static String project(int index) => _photo('project-$index', 1000, 1250);

  static String avatar(int index) => _photo('avatar-$index', 160, 160);
}

class ProjectData {
  const ProjectData({
    required this.title,
    required this.category,
    required this.year,
    required this.tags,
    required this.description,
    required this.image,
  });

  final String title;
  final String category;
  final String year;
  final List<String> tags;
  final String description;
  final String image;
}

class ServiceData {
  const ServiceData({required this.title, required this.description});

  final String title;
  final String description;
}

class StepData {
  const StepData({required this.title, required this.description});

  final String title;
  final String description;
}

class TestimonialData {
  const TestimonialData({
    required this.quote,
    required this.name,
    required this.role,
    required this.avatar,
  });

  final String quote;
  final String name;
  final String role;
  final String avatar;
}

enum CredentialKind { degree, certificate, inProgress }

class CredentialData {
  const CredentialData({
    required this.title,
    required this.issuer,
    required this.year,
    required this.kind,
    this.url,
    this.id,
  });

  final String title;
  final String issuer;
  final String year;
  final CredentialKind kind;
  final String? url;
  final String? id;
}

class StatData {
  const StatData({required this.value, required this.suffix});

  final int value;
  final String suffix;
}

class SiteContent {
  static final projects = <ProjectData>[
    ProjectData(
      title: 'Lorem Ipsum',
      category: 'Lorem',
      year: '2025',
      tags: const ['Lorem', 'Ipsum', 'Dolor'],
      description: Lorem.paragraph,
      image: Media.project(1),
    ),
    ProjectData(
      title: 'Dolor Sit',
      category: 'Ipsum',
      year: '2025',
      tags: const ['Sit', 'Amet', 'Elit'],
      description: Lorem.paragraph,
      image: Media.project(2),
    ),
    ProjectData(
      title: 'Amet Elit',
      category: 'Dolor',
      year: '2024',
      tags: const ['Lorem', 'Sed', 'Tempor'],
      description: Lorem.paragraph,
      image: Media.project(3),
    ),
    ProjectData(
      title: 'Consectetur',
      category: 'Amet',
      year: '2024',
      tags: const ['Ipsum', 'Magna', 'Aliqua'],
      description: Lorem.paragraph,
      image: Media.project(4),
    ),
  ];

  static final testimonials = <TestimonialData>[
    TestimonialData(
      quote:
          'Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore.',
      name: 'Lorem Ipsum',
      role: 'Dolor, Sit Amet',
      avatar: Media.avatar(1),
    ),
    TestimonialData(
      quote:
          'Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat.',
      name: 'Dolor Sit',
      role: 'Consectetur, Elit',
      avatar: Media.avatar(2),
    ),
    TestimonialData(
      quote:
          'Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.',
      name: 'Amet Elit',
      role: 'Adipiscing, Sed',
      avatar: Media.avatar(3),
    ),
  ];

  static const courses = <CredentialData>[
    CredentialData(
      title: 'Flutter web: Aplicaciones y páginas web profesionales',
      issuer: 'Udemy',
      year: 'Mar 2022',
      kind: CredentialKind.certificate,
      url: 'https://www.udemy.com/certificate/UC-c87d4b25-04ec-495b-94b1-fcd57da7aacf/',
    ),
    CredentialData(
      title: 'Aprende React + Firebase',
      issuer: 'Udemy',
      year: 'Mar 2021',
      kind: CredentialKind.certificate,
      url: 'https://www.udemy.com/certificate/UC-0dcdec20-6411-43ee-91cb-bc1d86b64872/',
    ),
    CredentialData(
      title: 'Curso de Desarrollo de Apps Móviles',
      issuer: 'Google España',
      year: 'Sep 2020',
      kind: CredentialKind.certificate,
      id: 'QBL BF7 EK9',
    ),
    CredentialData(
      title: 'Introducción al desarrollo web 1',
      issuer: 'Google España',
      year: 'Sep 2020',
      kind: CredentialKind.certificate,
      id: '2CM FXP LVD',
    ),
  ];

  static const stats = <StatData>[
    StatData(value: 6, suffix: '+'),
    StatData(value: 5, suffix: '+'),
    StatData(value: 24, suffix: 'h'),
    StatData(value: 2, suffix: ''),
  ];

  static const stack = <String>[
    'Flutter',
    'Python',
    'Firebase',
    'TypeScript',
    'React',
    'Node.js',
    'Docker',
    'APIs',
    'Git',
  ];
}
