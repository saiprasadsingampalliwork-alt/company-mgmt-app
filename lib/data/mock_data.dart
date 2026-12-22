import '../models/models.dart';
import '../utils/format.dart';

/// Sample records sized to the counts in the mobile UI spec.
class MockData {
  const MockData._();

  static List<Announcement> announcements() => const [
    Announcement(
      id: 'ann-1',
      title: 'Working Day Announcement on 21-08-2026',
      priority: 'High',
      author: 'Eswari Connects',
      body: 'Dear Team, This is to inform you that Friday, 21 August 2026, will be a working day because of the client delivery calendar. Please plan your week accordingly and update your task board before Thursday evening.',
      active: true,
      expiry: 'No expiry',
    ),
    Announcement(
      id: 'ann-2',
      title: 'Update on Office Timings',
      priority: 'Medium',
      author: 'Nandini Gottipati',
      body: 'Official office timings will be 10:00 AM to 7:00 PM from 1 September 2026. Kindly be at your desk by 10:00 AM. Client calls scheduled before 10:00 AM should be moved.',
      active: true,
      expiry: 'No expiry',
    ),
    Announcement(
      id: 'ann-3',
      title: 'Diwali holiday schedule',
      priority: 'High',
      author: 'Eswari Connects',
      body: 'The office will remain closed on 8 and 9 November 2026 for Diwali. Wishing everyone a bright festival. On-call support is limited to live campaigns.',
      active: true,
      expiry: 'Expires 10 Nov 2026',
    ),
    Announcement(
      id: 'ann-4',
      title: 'SEO reporting workshop',
      priority: 'Low',
      author: 'Team Leads',
      body: 'A short workshop on monthly SEO reports is scheduled for 18 November 2026 at 4:00 PM in the conference room. Bring one live account to review.',
      active: true,
      expiry: 'Expires 18 Nov 2026',
    ),
    Announcement(
      id: 'ann-5',
      title: 'New lead assignment process',
      priority: 'Medium',
      author: 'Eswari Connects',
      body: 'From this week, new leads will be assigned in the morning stand-up. Update the lead stage the same day so the pipeline stays accurate.',
      active: true,
      expiry: 'No expiry',
    ),
  ];

  static List<Holiday> holidays() => [
    for (final year in [2025, 2026, 2027]) ...[
      Holiday(
        date: DateTime(year, 1, 26),
        name: 'Republic Day',
        type: 'National',
      ),
      Holiday(date: DateTime(year, 3, 3), name: 'Holi', type: 'Religious'),
      Holiday(date: DateTime(year, 5, 1), name: 'Labour Day', type: 'Optional'),
      Holiday(
        date: DateTime(year, 8, 15),
        name: 'Independence Day',
        type: 'National',
      ),
      Holiday(
        date: DateTime(year, 10, 2),
        name: 'Gandhi Jayanti',
        type: 'National',
      ),
      Holiday(date: DateTime(year, 11, 8), name: 'Diwali', type: 'Religious'),
      Holiday(
        date: DateTime(year, 11, 9),
        name: 'Office closed after Diwali',
        type: 'Company',
      ),
      Holiday(
        date: DateTime(year, 11, 14),
        name: "Children's Day",
        type: 'Optional',
      ),
      Holiday(
        date: DateTime(year, 12, 25),
        name: 'Christmas',
        type: 'Religious',
      ),
    ],
  ];

  static List<CallRecord> calls() {
    const people = [
      ('Rahul Verma', 'Northstar Retail', '9848012345', 'SEO'),
      ('Anita Rao', 'Brightleaf Studio', '9908055421', 'Social media'),
      ('Mohan Reddy', 'Reddy Homes', '9000177832', 'Web design'),
      ('Priya Iyer', 'Lotus Clinics', '9811122233', 'SEO'),
      ('Kiran Nair', 'Coastal Foods', '9822233344', 'Content'),
      ('Divya Sharma', 'Studio Divya', '9833344455', 'Social media'),
      ('Arjun Patel', 'Patel Motors', '9844455566', 'Ads'),
      ('Meera Das', 'Greenleaf Foods', '9855566677', 'SEO'),
      ('Vikram Singh', 'Singh Logistics', '9866677788', 'Web design'),
      ('Lakshmi Menon', 'Temple Spa', '9877788899', 'Email'),
      ('Nikhil Joshi', 'Joshi Classes', '9888899900', 'SEO'),
      ('Pooja Kapoor', 'Kapoor Jewels', '9899900011', 'Social media'),
      ('Harish Chowdary', 'HC Interiors', '9700011122', 'Web design'),
      ('Sneha Bose', 'Bose Bakery', '9711122233', 'Content'),
      ('Ravi Pillai', 'Pillai Traders', '9722233344', 'SEO'),
      ('Anjali Kulkarni', 'Kulkarni Law', '9733344455', 'Email'),
      ('Karthik Shetty', 'Shetty Hotels', '9744455566', 'Ads'),
      ('Deepa Banerjee', 'Banerjee Prints', '9755566677', 'SEO'),
      ('Imran Khan', 'Khan Electronics', '9766677788', 'Web design'),
      ('Swathi Gupta', 'Gupta Optics', '9777788899', 'Social media'),
      ('Gopal Naidu', 'Naidu Farms', '9788899900', 'Content'),
      ('Neha Mishra', 'Mishra Tuition', '9799900011', 'SEO'),
      ('Farhan Ali', 'Ali Tours', '9600011122', 'Ads'),
      ('Nandini Rao', 'Paperlane', '9611122233', 'Email'),
    ];
    const notes = [
      'Discussed an SEO retainer. A proposal goes out this week.',
      'Asked for a callback after 4 PM.',
      'No answer on the first two attempts.',
    ];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      for (var index = 0; index < people.length; index++)
        CallRecord(
          id: 'call-${index + 1}',
          name: people[index].$1,
          company: people[index].$2,
          phone: formatPhone(people[index].$3),
          email: _email(people[index].$1, people[index].$2),
          status: _callStatus(index),
          services: [people[index].$4],
          createdAt: today.add(Duration(hours: 9, minutes: index * 12)),
          followUp: _followUp(index, today),
          notes: index < notes.length
              ? notes[index]
              : 'Logged during the morning calling block.',
        ),
    ];
  }

  static String _callStatus(int index) {
    if (index == 1 || (index >= 18 && index <= 20)) return 'Pending';
    if (index == 2 || index >= 21) return 'Not answered';
    return 'Answered';
  }

  static DateTime? _followUp(int index, DateTime today) {
    if (index == 1) return today.add(const Duration(hours: 16));
    if (index == 18) return today.add(const Duration(hours: 11));
    if (index == 19) return today.add(const Duration(days: 1, hours: 10));
    if (index == 7) return today.add(const Duration(days: 2, hours: 15));
    return null;
  }

  static List<Lead> leads() {
    final today = dateOnly(DateTime.now());
    const rows = [
      (
        'Sri Textiles',
        'Suresh Kumar',
        'Demo done',
        ['SEO', 'Social media'],
        '₹2,00,000 / month',
        'Medium',
        '₹5,00,000',
      ),
      (
        'Greenleaf Foods',
        'Meera Das',
        'New',
        ['SEO'],
        '₹80,000 / month',
        'High',
        '₹3,20,000',
      ),
      (
        'Northstar Retail',
        'Rahul Verma',
        'New',
        ['Social media'],
        '₹1,20,000 / month',
        'Medium',
        '₹4,50,000',
      ),
      (
        'Brightleaf Studio',
        'Anita Rao',
        'Presentation',
        ['Social media', 'Content'],
        '₹60,000 / month',
        'High',
        '₹1,80,000',
      ),
      (
        'Reddy Homes',
        'Mohan Reddy',
        'Quote',
        ['Web design'],
        '₹1,50,000 / month',
        'Low',
        '₹6,00,000',
      ),
      (
        'Lotus Clinics',
        'Priya Iyer',
        'New',
        ['SEO'],
        '₹90,000 / month',
        'Medium',
        '₹2,40,000',
      ),
      (
        'Coastal Foods',
        'Kiran Nair',
        'Demo done',
        ['Content'],
        '₹70,000 / month',
        'Medium',
        '₹2,10,000',
      ),
      (
        'Studio Divya',
        'Divya Sharma',
        'New',
        ['Social media'],
        '₹40,000 / month',
        'Low',
        '₹1,20,000',
      ),
      (
        'Patel Motors',
        'Arjun Patel',
        'Presentation',
        ['Ads'],
        '₹2,50,000 / month',
        'High',
        '₹8,00,000',
      ),
      (
        'Singh Logistics',
        'Vikram Singh',
        'New',
        ['Web design'],
        '₹1,10,000 / month',
        'Medium',
        '₹3,60,000',
      ),
      (
        'Temple Spa',
        'Lakshmi Menon',
        'Demo done',
        ['Email'],
        '₹55,000 / month',
        'Low',
        '₹1,40,000',
      ),
      (
        'Joshi Classes',
        'Nikhil Joshi',
        'New',
        ['SEO'],
        '₹45,000 / month',
        'Medium',
        '₹1,50,000',
      ),
      (
        'Kapoor Jewels',
        'Pooja Kapoor',
        'Quote',
        ['Social media'],
        '₹1,80,000 / month',
        'High',
        '₹7,20,000',
      ),
      (
        'HC Interiors',
        'Harish Chowdary',
        'New',
        ['Web design'],
        '₹95,000 / month',
        'Medium',
        '₹3,00,000',
      ),
      (
        'Bose Bakery',
        'Sneha Bose',
        'Demo done',
        ['Content'],
        '₹35,000 / month',
        'Low',
        '₹90,000',
      ),
      (
        'Pillai Traders',
        'Ravi Pillai',
        'New',
        ['SEO'],
        '₹75,000 / month',
        'Medium',
        '₹2,20,000',
      ),
      (
        'Kulkarni Law',
        'Anjali Kulkarni',
        'Presentation',
        ['Email'],
        '₹85,000 / month',
        'High',
        '₹2,80,000',
      ),
      (
        'Shetty Hotels',
        'Karthik Shetty',
        'New',
        ['Ads'],
        '₹3,00,000 / month',
        'High',
        '₹9,50,000',
      ),
      (
        'Banerjee Prints',
        'Deepa Banerjee',
        'Demo done',
        ['Web design'],
        '₹65,000 / month',
        'Medium',
        '₹2,00,000',
      ),
      (
        'Khan Electronics',
        'Imran Khan',
        'New',
        ['SEO'],
        '₹1,40,000 / month',
        'Medium',
        '₹4,20,000',
      ),
      (
        'Gupta Optics',
        'Swathi Gupta',
        'New',
        ['Social media'],
        '₹50,000 / month',
        'Low',
        '₹1,60,000',
      ),
      (
        'Naidu Farms',
        'Gopal Naidu',
        'Demo done',
        ['Content'],
        '₹30,000 / month',
        'Low',
        '₹80,000',
      ),
      (
        'Mishra Tuition',
        'Neha Mishra',
        'Presentation',
        ['SEO'],
        '₹25,000 / month',
        'Medium',
        '₹70,000',
      ),
      (
        'Ali Tours',
        'Farhan Ali',
        'New',
        ['Ads'],
        '₹1,00,000 / month',
        'High',
        '₹3,40,000',
      ),
      (
        'Paperlane',
        'Nandini Rao',
        'Quote',
        ['Email'],
        '₹48,000 / month',
        'Medium',
        '₹1,10,000',
      ),
      (
        'Harbour Studio',
        'Leela Thomas',
        'Demo done',
        ['Social media'],
        '₹72,000 / month',
        'Medium',
        '₹2,30,000',
      ),
    ];

    return [
      for (var index = 0; index < rows.length; index++)
        Lead(
          id: 'lead-${index + 1}',
          company: rows[index].$1,
          contact: rows[index].$2,
          phone: formatPhone(
            '98${(10000000 + index * 137).toString().padLeft(8, '0')}',
          ),
          email: _email(rows[index].$2, rows[index].$1),
          stage: rows[index].$3,
          services: rows[index].$4,
          budget: rows[index].$5,
          priority: rows[index].$6,
          projectValue: rows[index].$7,
          nextFollowUp: index == 0
              ? DateTime(2026, 11, 12, 11)
              : (index.isEven ? today.add(Duration(days: index % 5)) : null),
        ),
    ];
  }

  static List<TaskItem> tasks() {
    final today = dateOnly(DateTime.now());
    const rows = [
      ('Send SEO proposal', 'In progress', 'Sri Textiles', 'High', 'Proposal'),
      ('Schedule demo call', 'Pending', 'Greenleaf Foods', 'Medium', 'Call'),
      (
        'Share social calendar',
        'Pending',
        'Brightleaf Studio',
        'Medium',
        'Email',
      ),
      ('Collect brand assets', 'Pending', 'Patel Motors', 'High', 'Follow-up'),
      ('Follow up on quote', 'Pending', 'Kapoor Jewels', 'High', 'Call'),
      ('Prepare ad report', 'Pending', 'Shetty Hotels', 'Medium', 'Proposal'),
      ('Book discovery call', 'Pending', 'Ali Tours', 'Low', 'Meeting'),
      (
        'Send invoice reminder',
        'In progress',
        'Reddy Homes',
        'Medium',
        'Email',
      ),
      (
        'Review website wireframe',
        'In progress',
        'HC Interiors',
        'High',
        'Meeting',
      ),
      (
        'Confirm festival offer',
        'In progress',
        'Bose Bakery',
        'Low',
        'Follow-up',
      ),
      (
        'Update CRM notes',
        'In progress',
        'Northstar Retail',
        'Low',
        'Follow-up',
      ),
      ('Send case study', 'Completed', 'Lotus Clinics', 'Medium', 'Email'),
      (
        'Close November report',
        'Completed',
        'Coastal Foods',
        'High',
        'Proposal',
      ),
      ('Intro email to founder', 'Completed', 'Paperlane', 'Low', 'Email'),
    ];
    final dues = [
      today,
      DateTime(2026, 11, 12),
      today.add(const Duration(days: 1)),
      today.add(const Duration(days: 3)),
      today.subtract(const Duration(days: 1)),
      today.add(const Duration(days: 4)),
      today.add(const Duration(days: 2)),
      today,
      today.add(const Duration(days: 5)),
      today.add(const Duration(days: 1)),
      today.subtract(const Duration(days: 2)),
      today.subtract(const Duration(days: 6)),
      today.subtract(const Duration(days: 3)),
      today.subtract(const Duration(days: 8)),
    ];

    return [
      for (var index = 0; index < rows.length; index++)
        TaskItem(
          id: 'task-${index + 1}',
          title: rows[index].$1,
          status: rows[index].$2,
          company: rows[index].$3,
          priority: rows[index].$4,
          type: rows[index].$5,
          assignee: kAssignees[index % kAssignees.length],
          due: dues[index],
        ),
    ];
  }

  static List<Project> projects() => [
    Project(
      id: 'project-1',
      name: 'Koushik Residency',
      location: 'R636+H3F Chinnamusidivada, Andhra Pradesh',
      type: 'Apartment',
      status: 'Ready To Go',
      towerDetails: '5 floors, each floor 1 individual flat',
      minPrice: 9200000,
      maxPrice: 9200000,
      launchDate: DateTime(2026, 6, 1),
      possessionDate: DateTime(2026, 9, 1),
      description: 'Ready to move flat for sale at Sujatha Nagar, Pendurti. 3BHK, 2000 sft, east facing. 275 square yard plot with 55 square yard UDS. Five-floor project, one flat on each floor. Rate is ₹4,500 per sft, plus ₹2 lakhs for amenities.',
      flatAvailability: '4th and 5th floor available in both facings',
      amenities: const [
        'Lift',
        'Generator',
        'Transformer',
        'Water facility',
        'Car parking',
        'CC camera',
      ],
      landmarks: const ['Sujatha Nagar', 'Pendurti'],
      galleryCount: 2,
    ),
    Project(
      id: 'project-2',
      name: 'Vamsi Residency',
      location: 'Sujatha Nagar, Pendurti, Visakhapatnam',
      type: 'Apartment',
      status: 'Ongoing',
      towerDetails: '1 tower, 7 floors, 2 flats each',
      minPrice: 8660000,
      maxPrice: 12000000,
      launchDate: DateTime(2026, 3, 1),
      possessionDate: DateTime(2027, 1, 1),
      description: 'Ongoing apartment project with 2BHK and 3BHK homes. East and west facing flats, covered parking, and a backup generator for common areas.',
      flatAvailability: '2nd, 3rd and 6th floor available',
      amenities: const ['Lift', 'Car parking', 'Generator', 'Security'],
      landmarks: const ['Pendurti Railway Station'],
    ),
    Project(
      id: 'project-3',
      name: 'Sujatha Heights',
      location: 'Pendurti, Visakhapatnam',
      type: 'Apartment',
      status: 'Upcoming',
      towerDetails: '1 tower, 5 floors, 2 flats each',
      minPrice: 7500000,
      maxPrice: 9800000,
      launchDate: DateTime(2026, 8, 1),
      possessionDate: DateTime(2027, 6, 1),
      description: 'Upcoming 2BHK and 3BHK homes near the main Pendurti road. Each flat has a utility balcony and one reserved parking slot.',
      flatAvailability: 'Bookings open for floors 1 to 4',
      amenities: const ['Lift', 'Car parking', 'Water facility'],
      landmarks: const ['Pendurti Main Road'],
    ),
    Project(
      id: 'project-4',
      name: 'Greenfield Homes',
      location: 'Madhurawada, Visakhapatnam',
      type: 'Villa',
      status: 'Pre-Launch',
      towerDetails: '12 villas, ground plus one floor',
      minPrice: 14500000,
      maxPrice: 18600000,
      launchDate: DateTime(2026, 12, 1),
      description: 'Pre-launch villa row with private parking and a shared children’s play area. Plot sizes start at 200 square yards.',
      flatAvailability: '6 villas released in the first phase',
      amenities: const ['Car parking', 'Play area', '24x7 security'],
      landmarks: const ['Madhurawada Junction'],
    ),
    Project(
      id: 'project-5',
      name: 'Coastal Residency',
      location: 'MVP Colony, Visakhapatnam',
      type: 'Apartment',
      status: 'Ready To Go',
      towerDetails: '1 tower, 6 floors, 4 flats each',
      minPrice: 11000000,
      maxPrice: 14500000,
      launchDate: DateTime(2025, 11, 1),
      possessionDate: DateTime(2026, 4, 1),
      description: 'Ready homes close to the beach road. Mix of 3BHK east-facing flats with a sea-breeze balcony and covered parking in the cellar.',
      flatAvailability: 'Floor 2 west and floor 5 east still open',
      amenities: const ['Lift', 'Car parking', 'CC camera', 'Power backup'],
      landmarks: const ['MVP Beach Road'],
    ),
    Project(
      id: 'project-6',
      name: 'Lakshmi Enclave',
      location: 'Gajuwaka, Visakhapatnam',
      type: 'Apartment',
      status: 'Ongoing',
      towerDetails: '2 towers, 5 floors, 2 flats each',
      minPrice: 6800000,
      maxPrice: 6800000,
      launchDate: DateTime(2026, 2, 1),
      possessionDate: DateTime(2026, 11, 1),
      description: 'Compact 2BHK homes aimed at first-time buyers. Both towers share a borewell, a lift, and open parking along the front.',
      flatAvailability: 'Tower B, floors 3 and 4 available',
      amenities: const ['Lift', 'Water facility', 'Car parking'],
      landmarks: const ['Gajuwaka Bus Station'],
    ),
  ];

  static List<ActivityEntry> activity() => [
    ActivityEntry(
      id: 'log-1',
      actor: 'Shivani Sangaru',
      action: 'converted a customer to a lead',
      target: 'Sri Textiles',
      category: 'Lead',
      at: DateTime(2026, 11, 12, 10, 24),
    ),
    ActivityEntry(
      id: 'log-2',
      actor: 'SAILAJA',
      action: 'logged a call',
      target: 'Rahul Verma · Answered',
      category: 'Call',
      at: DateTime(2026, 11, 12, 9, 40),
    ),
    ActivityEntry(
      id: 'log-3',
      actor: 'JAHNAVI',
      action: 'signed in',
      target: 'Staff / Manager',
      category: 'Sign in',
      at: DateTime(2026, 11, 12, 9, 5),
    ),
    ActivityEntry(
      id: 'log-4',
      actor: 'Bondada Sravani',
      action: 'updated flat availability',
      target: 'Koushik Residency',
      category: 'Project',
      at: DateTime(2026, 11, 11, 16, 18),
    ),
    ActivityEntry(
      id: 'log-5',
      actor: 'Bhamidipati Venkata Krishna Avinash',
      action: 'moved a lead to Demo done',
      target: 'Greenleaf Foods',
      category: 'Lead',
      at: DateTime(2026, 11, 11, 14, 2),
    ),
    ActivityEntry(
      id: 'log-6',
      actor: 'Shivani Sangaru',
      action: 'set a follow-up',
      target: 'Anita Rao · today',
      category: 'Call',
      at: DateTime(2026, 11, 11, 11, 27),
    ),
    ActivityEntry(
      id: 'log-7',
      actor: 'SAILAJA',
      action: 'added a project',
      target: 'Vamsi Residency',
      category: 'Project',
      at: DateTime(2026, 11, 10, 17, 45),
    ),
    ActivityEntry(
      id: 'log-8',
      actor: 'JAHNAVI',
      action: 'marked a call as not answered',
      target: 'Mohan Reddy',
      category: 'Call',
      at: DateTime(2026, 11, 10, 15, 12),
    ),
    ActivityEntry(
      id: 'log-9',
      actor: 'Bondada Sravani',
      action: 'converted a customer to a lead',
      target: 'Patel Motors',
      category: 'Lead',
      at: DateTime(2026, 11, 4, 12, 36),
    ),
    ActivityEntry(
      id: 'log-10',
      actor: 'Shivani Sangaru',
      action: 'signed in',
      target: 'Staff / Manager',
      category: 'Sign in',
      at: DateTime(2026, 11, 4, 9, 1),
    ),
    ActivityEntry(
      id: 'log-11',
      actor: 'SAILAJA',
      action: 'changed the project status',
      target: 'Sujatha Heights · Upcoming',
      category: 'Project',
      at: DateTime(2026, 10, 28, 18, 20),
    ),
    ActivityEntry(
      id: 'log-12',
      actor: 'Bhamidipati Venkata Krishna Avinash',
      action: 'logged a call',
      target: 'Priya Iyer · Answered',
      category: 'Call',
      at: DateTime(2026, 10, 27, 13, 8),
    ),
    ActivityEntry(
      id: 'log-13',
      actor: 'Shivani Sangaru',
      action: 'converted a customer to a lead',
      target: 'Shetty Hotels',
      category: 'Lead',
      at: DateTime(2026, 10, 18, 11, 52),
    ),
    ActivityEntry(
      id: 'log-14',
      actor: 'JAHNAVI',
      action: 'added a lead note',
      target: 'HC Interiors',
      category: 'Lead',
      at: DateTime(2026, 10, 15, 16, 44),
    ),
  ];

  static String _email(String name, String company) {
    final user = name.toLowerCase().replaceAll(' ', '.');
    final host = company.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return '$user@$host.example';
  }
}
