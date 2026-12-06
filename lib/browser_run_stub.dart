import 'judge0.dart' show RunResult;

void warm(String runner) {}

void prepare(String runner, String code, String lang) {}

bool ready(String runner) => false;

Future<RunResult?> run(String runner, String code, String stdin, Duration limit, String? file, [String lang = 'cpp']) async => null;
