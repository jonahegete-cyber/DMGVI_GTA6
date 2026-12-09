using Microsoft.Win32;
using System.Diagnostics;
using System.IO;
using System.Text.Json;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace EXEVI_GTA6;

public partial class MainWindow : Window
{
    private readonly string _settingsFile = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "EXEVI_GTA6", "settings.json");
    private string _gameFolder = AppContext.BaseDirectory.TrimEnd(Path.DirectorySeparatorChar);
    private string? _layerFolder;
    private bool _loadingSettings;
    private bool _launching;

    private string LayerFolder => _layerFolder
        ?? Environment.GetEnvironmentVariable("OPENSCARLETT_DIR")
        ?? Path.Combine(AppContext.BaseDirectory, "OpenScarlett");

    private string RunnerPath => Path.Combine(LayerFolder, "tools", "xsl-run");
    private bool HasGameConfig => File.Exists(Path.Combine(_gameFolder, "MicrosoftGame.config"));

    public MainWindow()
    {
        InitializeComponent();
        PopulateQualityOptions();
        LoadSettings();
        RefreshStatus();
    }

    private void PopulateQualityOptions()
    {
        foreach (var combo in SettingCombos())
        {
            combo.Items.Clear();
            combo.Items.Add("DEFAULT");
            combo.Items.Add("LOW");
            combo.Items.Add("MEDIUM");
            combo.Items.Add("HIGH");
            combo.Items.Add("ULTRA");
            combo.SelectedIndex = 0;
        }
    }

    private ComboBox[] SettingCombos() =>
    [
        TextureCombo, LightingCombo, ShadowCombo, ReflectionCombo,
        EffectsCombo, DistanceCombo, AaCombo, ResolutionCombo
    ];

    private void RefreshStatus()
    {
        bool gameReady = HasGameConfig;
        bool layerReady = File.Exists(RunnerPath);
        GameFolderText.Text = _gameFolder;
        GameStatus.Text = gameReady
            ? "MicrosoftGame.config found"
            : "MicrosoftGame.config was not found. Select the folder containing the game configuration.";
        LayerStatus.Text = layerReady
            ? "OpenScarlett xsl-run found"
            : "Runner missing. Select your built OpenScarlett folder; it must contain tools\\xsl-run.";
        StatusText.Text = gameReady && layerReady
            ? "Game folder and compatibility runner detected."
            : "Select the correct game folder and configure OpenScarlett.";
        FooterText.Text = gameReady && layerReady ? "Launcher ready" : "Setup required";
        LaunchButton.IsEnabled = gameReady && layerReady && !_launching;
    }

    private async void LaunchButton_Click(object sender, RoutedEventArgs e)
    {
        RefreshStatus();
        if (!HasGameConfig || !File.Exists(RunnerPath))
        {
            MessageBox.Show("Select a game folder containing MicrosoftGame.config and a built OpenScarlett folder containing tools\\xsl-run.",
                "EXEVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        string? python = FindOnPath("py.exe") ?? FindOnPath("python.exe");
        if (python is null)
        {
            MessageBox.Show("Python 3 was not found. Install Python 3 and make sure it is available on PATH.",
                "EXEVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        Process? process = null;
        try
        {
            _launching = true;
            LaunchButton.IsEnabled = false;
            StatusText.Text = "Starting OpenScarlett...";
            FooterText.Text = "Launching compatibility layer";

            var start = new ProcessStartInfo
            {
                FileName = python,
                WorkingDirectory = _gameFolder,
                UseShellExecute = false,
                CreateNoWindow = true,
                RedirectStandardOutput = true,
                RedirectStandardError = true
            };

            if (Path.GetFileName(python).Equals("py.exe", StringComparison.OrdinalIgnoreCase))
                start.ArgumentList.Add("-3");
            start.ArgumentList.Add(RunnerPath);
            start.ArgumentList.Add(_gameFolder);

            process = new Process { StartInfo = start, EnableRaisingEvents = true };
            if (!process.Start())
                throw new InvalidOperationException("OpenScarlett could not be started.");

            string logDirectory = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "EXEVI_GTA6", "Logs");
            Directory.CreateDirectory(logDirectory);
            string logFile = Path.Combine(logDirectory, $"launch-{DateTime.Now:yyyyMMdd-HHmmss}.log");

            StatusText.Text = "OpenScarlett is running. The launcher remains responsive.";
            FooterText.Text = "Game process running";

            var stdoutTask = CopyOutputAsync(process.StandardOutput, logFile + ".stdout.txt");
            var stderrTask = CopyOutputAsync(process.StandardError, logFile + ".stderr.txt");
            await process.WaitForExitAsync();
            await Task.WhenAll(stdoutTask, stderrTask);

            StatusText.Text = $"OpenScarlett exited with code {process.ExitCode}. Log: {logFile}";
            FooterText.Text = $"Runner exit code: {process.ExitCode}";
        }
        catch (Exception ex)
        {
            StatusText.Text = "Launch failed. Check the setup and log.";
            FooterText.Text = "Launch error";
            MessageBox.Show(ex.Message, "EXEVI_GTA6 - Launch error", MessageBoxButton.OK, MessageBoxImage.Error);
        }
        finally
        {
            process?.Dispose();
            _launching = false;
            RefreshStatus();
        }
    }

    private static async Task CopyOutputAsync(StreamReader reader, string logFile)
    {
        while (await reader.ReadLineAsync() is { } line)
            await File.AppendAllTextAsync(logFile, line + Environment.NewLine);
    }

    private static string? FindOnPath(string fileName)
    {
        string? path = Environment.GetEnvironmentVariable("PATH");
        if (string.IsNullOrWhiteSpace(path)) return null;

        foreach (string part in path.Split(Path.PathSeparator, StringSplitOptions.RemoveEmptyEntries))
        {
            string candidate = Path.Combine(part.Trim('"'), fileName);
            if (File.Exists(candidate)) return candidate;
        }
        return null;
    }

    private void GameFolderButton_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFolderDialog { Title = "Select the game folder containing MicrosoftGame.config" };
        if (dialog.ShowDialog() == true)
        {
            _gameFolder = dialog.FolderName;
            SaveSettings();
            RefreshStatus();
        }
    }

    private void OpenGameFolderButton_Click(object sender, RoutedEventArgs e)
    {
        try
        {
            if (Directory.Exists(_gameFolder))
                Process.Start(new ProcessStartInfo("explorer.exe", _gameFolder) { UseShellExecute = true });
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "EXEVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void LayerFolderButton_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFolderDialog { Title = "Select the built OpenScarlett folder" };
        if (dialog.ShowDialog() == true)
        {
            _layerFolder = dialog.FolderName;
            SaveSettings();
            RefreshStatus();
        }
    }

    private void PresetCombo_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_loadingSettings || PresetCombo.SelectedItem is not ComboBoxItem selected) return;
        string preset = selected.Content?.ToString() ?? "DEFAULT";
        foreach (var combo in SettingCombos())
            combo.SelectedItem = preset;
        SaveSettings();
    }

    private void Setting_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_loadingSettings) return;
        SaveSettings();
    }

    private void SaveSettingsButton_Click(object sender, RoutedEventArgs e)
    {
        SaveSettings();
        FooterText.Text = "Settings saved";
        StatusText.Text = "Your launcher preferences have been saved.";
    }

    private void SaveSettings()
    {
        if (_loadingSettings) return;
        try
        {
            Directory.CreateDirectory(Path.GetDirectoryName(_settingsFile)!);
            var settings = new LauncherSettings
            {
                GameFolder = _gameFolder,
                LayerFolder = _layerFolder,
                Preset = (PresetCombo.SelectedItem as ComboBoxItem)?.Content?.ToString() ?? "DEFAULT",
                Texture = TextureCombo.SelectedItem?.ToString() ?? "DEFAULT",
                Lighting = LightingCombo.SelectedItem?.ToString() ?? "DEFAULT",
                Shadows = ShadowCombo.SelectedItem?.ToString() ?? "DEFAULT",
                Reflections = ReflectionCombo.SelectedItem?.ToString() ?? "DEFAULT",
                Effects = EffectsCombo.SelectedItem?.ToString() ?? "DEFAULT",
                ViewDistance = DistanceCombo.SelectedItem?.ToString() ?? "DEFAULT",
                AntiAliasing = AaCombo.SelectedItem?.ToString() ?? "DEFAULT",
                ResolutionScale = ResolutionCombo.SelectedItem?.ToString() ?? "DEFAULT"
            };
            File.WriteAllText(_settingsFile, JsonSerializer.Serialize(settings, new JsonSerializerOptions { WriteIndented = true }));
        }
        catch (Exception ex)
        {
            FooterText.Text = "Could not save settings";
            Debug.WriteLine(ex);
        }
    }

    private void LoadSettings()
    {
        _loadingSettings = true;
        try
        {
            if (!File.Exists(_settingsFile)) return;
            var settings = JsonSerializer.Deserialize<LauncherSettings>(File.ReadAllText(_settingsFile));
            if (settings is null) return;

            if (!string.IsNullOrWhiteSpace(settings.GameFolder) && Directory.Exists(settings.GameFolder))
                _gameFolder = settings.GameFolder;
            if (!string.IsNullOrWhiteSpace(settings.LayerFolder) && Directory.Exists(settings.LayerFolder))
                _layerFolder = settings.LayerFolder;

            SelectPreset(settings.Preset);
            SetSelection(TextureCombo, settings.Texture);
            SetSelection(LightingCombo, settings.Lighting);
            SetSelection(ShadowCombo, settings.Shadows);
            SetSelection(ReflectionCombo, settings.Reflections);
            SetSelection(EffectsCombo, settings.Effects);
            SetSelection(DistanceCombo, settings.ViewDistance);
            SetSelection(AaCombo, settings.AntiAliasing);
            SetSelection(ResolutionCombo, settings.ResolutionScale);
        }
        catch (Exception ex)
        {
            Debug.WriteLine($"Settings could not be loaded: {ex}");
        }
        finally
        {
            _loadingSettings = false;
        }
    }

    private void SelectPreset(string? value)
    {
        string preset = string.IsNullOrWhiteSpace(value) ? "DEFAULT" : value;
        foreach (ComboBoxItem item in PresetCombo.Items)
        {
            if (item.Content?.ToString() == preset)
            {
                PresetCombo.SelectedItem = item;
                return;
            }
        }
        PresetCombo.SelectedIndex = 0;
    }

    private static void SetSelection(ComboBox combo, string? value)
    {
        string selection = string.IsNullOrWhiteSpace(value) ? "DEFAULT" : value;
        combo.SelectedItem = combo.Items.Contains(selection) ? selection : "DEFAULT";
    }

    private void Header_MouseLeftButtonDown(object sender, MouseButtonEventArgs e)
    {
        if (e.ButtonState == MouseButtonState.Pressed)
            DragMove();
    }

    private void CloseButton_Click(object sender, RoutedEventArgs e) => Close();

    private sealed class LauncherSettings
    {
        public string? GameFolder { get; set; }
        public string? LayerFolder { get; set; }
        public string? Preset { get; set; }
        public string? Texture { get; set; }
        public string? Lighting { get; set; }
        public string? Shadows { get; set; }
        public string? Reflections { get; set; }
        public string? Effects { get; set; }
        public string? ViewDistance { get; set; }
        public string? AntiAliasing { get; set; }
        public string? ResolutionScale { get; set; }
    }
}
