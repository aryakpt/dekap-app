abstract final class Routes {
  static const welcome = '/welcome';
  static const consent = '/onboarding/consent';
  static const phase = '/onboarding/phase';
  static const phaseData = '/onboarding/data';
  static const premature = '/onboarding/premature';
  static const home = '/home';
  static const birth = '/birth';
  static const log = '/log';
  static const periodForm = '/log/period';
  static String logKind(String kind) => '/log/kind/$kind';
  static String logForm(String kind) => '/log/form/$kind';
  static const checklist = '/log/checklist';
  static const careTargets = '/log/targets';
  static const schedule = '/schedule';
  static const appointment = '/schedule/appointment';
  static const reminders = '/schedule/reminders';
  static String immunizationForm(Object month) =>
      '/schedule/immunization/$month';
  static const profile = '/profile';
  static const editPhase = '/profile/edit';
  static const endPhase = '/profile/end';
  static const memories = '/profile/memories';
  static const report = '/profile/report';
  static const deleteData = '/profile/delete';
  static const switchPhase = '/profile/phase';
  static String switchPhaseData(String phase) => '$switchPhase/$phase';
  static const designSystem = '/design-system';
}
