abstract final class Routes {
  static const welcome = '/welcome';
  static const consent = '/onboarding/consent';
  static const phase = '/onboarding/phase';
  static const phaseData = '/onboarding/data';
  static const premature = '/onboarding/premature';
  static const home = '/home';
  static const log = '/log';
  static const periodForm = '/log/period';
  static const charts = '/charts';
  static const schedule = '/schedule';
  static const profile = '/profile';
  static const editPhase = '/profile/edit';
  static const switchPhase = '/profile/phase';
  static String switchPhaseData(String phase) => '$switchPhase/$phase';
  static const designSystem = '/design-system';
}
