/// Demo vs production (PRD §17).
enum AppMode { demo, production }

class AppConfig {
  const AppConfig({
    this.mode = AppMode.demo,
    this.backendUrl = 'http://localhost:8000',
    this.useBundledData = true,
    this.simulateTransactions = true,
    this.simulateSwarm = true,
    this.enableSlm = false,
    this.enableVoice = true,
  });

  final AppMode mode;
  final String backendUrl;
  final bool useBundledData;
  final bool simulateTransactions;
  final bool simulateSwarm;
  final bool enableSlm;
  final bool enableVoice;

  static const AppConfig instance = AppConfig();
}
