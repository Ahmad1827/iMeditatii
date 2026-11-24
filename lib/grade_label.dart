// =============================================================================
// WHAT A GRADE IS CALLED
//   The problems are filed by grade ("9" ... "12") and, next to the grades, by
//   sections that aren't a grade ("AcadNet", "Olimpiade": a contest's problems,
//   for every high-school year). A grade reads "clasa a IX-a"; a section keeps
//   its name.
// =============================================================================

const Map<String, String> gradeRoman = {'9': 'IX', '10': 'X', '11': 'XI', '12': 'XII'};

/// A school grade ("9"), not a section like "AcadNet".
bool isSchoolGrade(String g) => int.tryParse(g) != null;

/// The sections after the grades, in this order.
const List<String> gradeSections = ['AcadNet', 'Olimpiade'];

/// The grades in order, then the sections ([gradeSections], then any other).
int compareGrades(String a, String b) {
  int rank(String g) {
    final n = int.tryParse(g);
    if (n != null) return n;
    final i = gradeSections.indexOf(g);
    return 100 + (i < 0 ? gradeSections.length : i);
  }

  final r = rank(a).compareTo(rank(b));
  return r != 0 ? r : a.compareTo(b);
}

/// "a IX-a", or the section's name.
String gradeShort(String g) => isSchoolGrade(g) ? 'a ${gradeRoman[g] ?? g}-a' : g;

/// "Clasa a IX-a", or the section's name.
String gradeTitle(String g) => isSchoolGrade(g) ? 'Clasa a ${gradeRoman[g] ?? g}-a' : g;

/// "clasa a 9-a" (as the grade is written), or the section's name.
String gradeInline(String g) => isSchoolGrade(g) ? 'clasa a $g-a' : g;
