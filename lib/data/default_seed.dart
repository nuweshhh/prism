import '../models/prism_models.dart';

class DefaultSeed {
  static List<Teacher> teachers() => const [
    Teacher(id: 't_sr_sahoo', name: 'Smruti Rekh. Sahoo', designation: 'Tutor'),
    Teacher(id: 't_a_das', name: 'Aditi Das', designation: 'Tutor'),
    Teacher(id: 't_r_bhol', name: 'Rajashree Bhol', designation: 'Tutor'),
    Teacher(id: 't_k_bal', name: 'Karishma Bal', designation: 'Tutor'),
    Teacher(id: 't_s_sonalika', name: 'Soumya Sonalika', designation: 'Professor'),
    Teacher(id: 't_r_das', name: 'Rojalin Dash', designation: 'Asso. Prof'),
    Teacher(id: 't_sp_sahoo', name: 'Smruti Pragyan Sahoo', designation: 'Asst. Prof'),
    Teacher(id: 't_s_biswal', name: 'Soudamini Biswal', designation: 'Asst. Prof'),
    Teacher(id: 't_s_dalal', name: 'Sinthia Dalal'),
    Teacher(id: 't_sr_das', name: 'Smruti Rekha Das', designation: 'Tutor'),
    Teacher(id: 't_p_roy', name: 'Prativa Ray', designation: 'Asst. Prof'),
    Teacher(id: 't_b_lenka', name: 'Bishnupriya Lenka', designation: 'Asst. Prof'),
    Teacher(id: 't_s_karmakar', name: 'Sohini Karmakar', designation: 'Tutor'),
    Teacher(id: 't_external', name: 'External Faculty'),
  ];

  static List<Subject> subjects() => const [
    Subject(
      id: 'sub_fon',
      name: 'FON-I',
      shortCode: 'FON',
      teacherIds: ['t_sr_sahoo', 't_a_das', 't_r_bhol', 't_k_bal'],
    ),
    Subject(
      id: 'sub_anat',
      name: 'Applied Anatomy',
      shortCode: 'ANAT',
      teacherIds: ['t_s_sonalika', 't_r_das', 't_sp_sahoo'],
    ),
    Subject(
      id: 'sub_psyc',
      name: 'Applied Psychology',
      shortCode: 'PSYC',
      teacherIds: ['t_s_biswal', 't_s_dalal', 't_sr_das'],
    ),
    Subject(
      id: 'sub_soci',
      name: 'Applied Sociology',
      shortCode: 'SOCI',
      teacherIds: ['t_p_roy', 't_b_lenka'],
    ),
    Subject(
      id: 'sub_phys',
      name: 'Applied Physiology',
      shortCode: 'PHYS',
      teacherIds: ['t_external', 't_s_karmakar'],
    ),
    Subject(
      id: 'sub_eng',
      name: 'English',
      shortCode: 'ENG',
      teacherIds: ['t_external'],
    ),
    Subject(
      id: 'sub_clin',
      name: 'Clinical Posting',
      shortCode: 'CLIN',
      teacherIds: [],
    ),
    Subject(
      id: 'sub_lab',
      name: 'FON Lab / Library',
      shortCode: 'LAB',
      teacherIds: [],
    ),
  ];

  static List<ScheduleEntry> schedule() => const [
    // MONDAY (1)
    ScheduleEntry(id: 'mon_1', weekday: 1, startTime: '08:00', endTime: '12:00', subjectId: 'sub_clin'),
    ScheduleEntry(id: 'mon_2', weekday: 1, startTime: '12:00', endTime: '13:00', subjectId: 'sub_anat', teacherId: 't_sp_sahoo'),
    ScheduleEntry(id: 'mon_l', weekday: 1, startTime: '13:00', endTime: '14:00', isLunch: true, note: 'Lunch Break'),
    ScheduleEntry(id: 'mon_3', weekday: 1, startTime: '14:00', endTime: '15:00', subjectId: 'sub_fon', teacherId: 't_sr_sahoo'),
    ScheduleEntry(id: 'mon_4', weekday: 1, startTime: '15:00', endTime: '16:00', subjectId: 'sub_lab'),
    ScheduleEntry(id: 'mon_5', weekday: 1, startTime: '16:00', endTime: '17:00', subjectId: 'sub_fon', teacherId: 't_r_bhol'),

    // TUESDAY (2)
    ScheduleEntry(id: 'tue_1', weekday: 2, startTime: '08:00', endTime: '12:00', subjectId: 'sub_clin'),
    ScheduleEntry(id: 'tue_2', weekday: 2, startTime: '12:00', endTime: '13:00', subjectId: 'sub_anat', teacherId: 't_r_das'),
    ScheduleEntry(id: 'tue_l', weekday: 2, startTime: '13:00', endTime: '14:00', isLunch: true, note: 'Lunch Break'),
    ScheduleEntry(id: 'tue_3', weekday: 2, startTime: '14:00', endTime: '15:00', subjectId: 'sub_eng', teacherId: 't_external'),
    ScheduleEntry(id: 'tue_4', weekday: 2, startTime: '15:00', endTime: '16:00', subjectId: 'sub_eng', teacherId: 't_external'),
    ScheduleEntry(id: 'tue_5', weekday: 2, startTime: '16:00', endTime: '17:00', subjectId: 'sub_lab'),

    // WEDNESDAY (3)
    ScheduleEntry(id: 'wed_1', weekday: 3, startTime: '08:00', endTime: '11:00', subjectId: 'sub_clin'),
    ScheduleEntry(id: 'wed_2', weekday: 3, startTime: '11:00', endTime: '12:00', subjectId: 'sub_phys', teacherId: 't_external'),
    ScheduleEntry(id: 'wed_3', weekday: 3, startTime: '12:00', endTime: '13:00', subjectId: 'sub_fon', teacherId: 't_a_das'),
    ScheduleEntry(id: 'wed_l', weekday: 3, startTime: '13:00', endTime: '14:00', isLunch: true, note: 'Lunch Break'),
    ScheduleEntry(id: 'wed_4', weekday: 3, startTime: '14:00', endTime: '15:00', subjectId: 'sub_psyc', teacherId: 't_s_biswal'),
    ScheduleEntry(id: 'wed_5', weekday: 3, startTime: '15:00', endTime: '16:00', subjectId: 'sub_lab'),
    ScheduleEntry(id: 'wed_6', weekday: 3, startTime: '16:00', endTime: '17:00', subjectId: 'sub_fon', teacherId: 't_k_bal'),

    // THURSDAY (4)
    ScheduleEntry(id: 'thu_1', weekday: 4, startTime: '08:00', endTime: '11:00', subjectId: 'sub_clin'),
    ScheduleEntry(id: 'thu_2', weekday: 4, startTime: '11:00', endTime: '12:00', subjectId: 'sub_phys', teacherId: 't_external'),
    ScheduleEntry(id: 'thu_3', weekday: 4, startTime: '12:00', endTime: '13:00', subjectId: 'sub_soci', teacherId: 't_b_lenka'),
    ScheduleEntry(id: 'thu_l', weekday: 4, startTime: '13:00', endTime: '14:00', isLunch: true, note: 'Lunch Break'),
    ScheduleEntry(id: 'thu_4', weekday: 4, startTime: '14:00', endTime: '15:00', subjectId: 'sub_phys', teacherId: 't_s_karmakar'),
    ScheduleEntry(id: 'thu_5', weekday: 4, startTime: '15:00', endTime: '16:00', subjectId: 'sub_lab'),
    ScheduleEntry(id: 'thu_6', weekday: 4, startTime: '16:00', endTime: '17:00', subjectId: 'sub_fon', teacherId: 't_k_bal'),

    // FRIDAY (5)
    ScheduleEntry(id: 'fri_1', weekday: 5, startTime: '08:00', endTime: '12:00', subjectId: 'sub_clin'),
    ScheduleEntry(id: 'fri_2', weekday: 5, startTime: '12:00', endTime: '13:00', subjectId: 'sub_anat', teacherId: 't_s_sonalika'),
    ScheduleEntry(id: 'fri_l', weekday: 5, startTime: '13:00', endTime: '14:00', isLunch: true, note: 'Lunch Break'),
    ScheduleEntry(id: 'fri_3', weekday: 5, startTime: '14:00', endTime: '15:00', subjectId: 'sub_fon', teacherId: 't_r_bhol'),
    ScheduleEntry(id: 'fri_4', weekday: 5, startTime: '15:00', endTime: '16:00', subjectId: 'sub_lab'),
    ScheduleEntry(id: 'fri_5', weekday: 5, startTime: '16:00', endTime: '17:00', subjectId: 'sub_psyc', teacherId: 't_sr_das'),

    // SATURDAY (6)
    ScheduleEntry(id: 'sat_1', weekday: 6, startTime: '09:00', endTime: '10:00', subjectId: 'sub_phys', teacherId: 't_s_karmakar'),
    ScheduleEntry(id: 'sat_2', weekday: 6, startTime: '10:00', endTime: '11:00', subjectId: 'sub_soci', teacherId: 't_p_roy'),
    ScheduleEntry(id: 'sat_3', weekday: 6, startTime: '11:00', endTime: '12:00', subjectId: 'sub_anat', teacherId: 't_r_das'),
    ScheduleEntry(id: 'sat_4', weekday: 6, startTime: '12:00', endTime: '13:00', subjectId: 'sub_psyc', teacherId: 't_s_dalal'),
    ScheduleEntry(id: 'sat_l', weekday: 6, startTime: '13:00', endTime: '14:00', isLunch: true, note: 'Lunch Break'),
    ScheduleEntry(id: 'sat_5', weekday: 6, startTime: '14:00', endTime: '15:00', subjectId: 'sub_anat', teacherId: 't_s_sonalika'),
    ScheduleEntry(id: 'sat_6', weekday: 6, startTime: '15:00', endTime: '16:00', subjectId: 'sub_lab'),
    ScheduleEntry(id: 'sat_7', weekday: 6, startTime: '16:00', endTime: '17:00', subjectId: 'sub_psyc', teacherId: 't_s_biswal'),
  ];
}