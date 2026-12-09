using Microsoft.Win32;
using System.Diagnostics;
using System.IO;
using System.Text.Json;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace DMGVI_GTA6;

public partial class MainWindow : Window
{
    private readonly string _settingsFile = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "DMGVI_GTA6", "settings.json");
    private string _gameFolder = Environment.GetFolderPath(Environment.SpecialFolder.MyDocuments);
    private string _gameExecutable = string.Empty;
    private bool _loadingSettings;

    public MainWindow()
    {
        InitializeComponent();
        PopulateQualityOptions();
        LoadSettings();
        RefreshStatus();
        RefreshDeviceInfo();
    }

    private ComboBox[] SettingCombos() =>
    [
        TextureCombo, LightingCombo, ShadowCombo, ReflectionCombo,
        EffectsCombo, DistanceCombo, AaCombo, ResolutionCombo
    ];

    private void PopulateQualityOptions()
    {
        foreach (var combo in SettingCombos())
        {
            combo.Items.Clear();
            foreach (string value in new[] { "DEFAULT", "LOW", "MEDIUM", "HIGH", "ULTRA" })
                combo.Items.Add(value);
            combo.SelectedIndex = 0;
        }
    }

    private void RefreshStatus()
    {
        GameFolderText.Text = _gameFolder;
        if (FindName("GameExecutableText") is TextBlock executableLabel)
            executableLabel.Text = string.IsNullOrWhiteSpace(_gameExecutable) ? "No .exe selected" : _gameExecutable;
        bool exists = Directory.Exists(_gameFolder);
        GameStatus.Text = exists ? "Folder selected and accessible" : "Folder is not available";
        StatusText.Text = exists ? "Folder selected. Launcher interface is ready." : "Select a folder to configure the launcher.";
        FooterText.Text = exists ? "READY" : "FOLDER NOT FOUND";
    }

    private void LaunchButton_Click(object sender, RoutedEventArgs e)
    {
        if (string.IsNullOrWhiteSpace(_gameExecutable) || !File.Exists(_gameExecutable))
        {
            StatusText.Text = "Select the game's Windows executable first.";
            FooterText.Text = "GAME EXE NOT SELECTED";
            MessageBox.Show(
                "Choose the actual Windows game .exe with SELECT GAME EXE. DMGVI_GTA6 will then start that file directly.",
                "DMGVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Information);
            return;
        }

        try
        {
            string? workingDirectory = Path.GetDirectoryName(_gameExecutable);
            var startInfo = new ProcessStartInfo
            {
                FileName = _gameExecutable,
                WorkingDirectory = string.IsNullOrWhiteSpace(workingDirectory)
                    ? Environment.CurrentDirectory
                    : workingDirectory,
                UseShellExecute = true
            };
            Process.Start(startInfo);
            StatusText.Text = $"Started directly: {Path.GetFileName(_gameExecutable)}";
            FooterText.Text = "GAME PROCESS STARTED";
        }
        catch (Exception ex)
        {
            StatusText.Text = "Could not start the selected game executable.";
            FooterText.Text = "LAUNCH ERROR";
            MessageBox.Show(ex.Message, "DMGVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void SelectGameExeButton_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFileDialog
        {
            Title = "Select the Windows game executable",
            Filter = "Windows applications (*.exe)|*.exe",
            CheckFileExists = true,
            Multiselect = false
        };

        if (dialog.ShowDialog() == true)
        {
            _gameExecutable = dialog.FileName;
            _gameFolder = Path.GetDirectoryName(_gameExecutable) ?? _gameFolder;
            SaveSettings();
            RefreshStatus();
        }
    }


    private TextBlock DeviceLabel(string name) =>
        FindName(name) as TextBlock
        ?? throw new InvalidOperationException($"XAML element '{name}' was not found.");

    private void RefreshDeviceInfo()
    {
        DeviceLabel("DeviceOsText").Text = Environment.OSVersion.VersionString;
        DeviceLabel("DeviceCpuText").Text = $"{Environment.ProcessorCount} logical processor(s)";
        long memoryBytes = GC.GetGCMemoryInfo().TotalAvailableMemoryBytes;
        DeviceLabel("DeviceMemoryText").Text = memoryBytes > 0
            ? $"{memoryBytes / 1024d / 1024d / 1024d:0.0} GB available to Windows"
            : "Memory information unavailable";
    }

    private void CheckControllerButton_Click(object sender, RoutedEventArgs e)
    {
        try
        {
            var connected = new List<int>();
            for (uint slot = 0; slot < 4; slot++)
            {
                if (XInputGetState(slot, out _) == 0)
                    connected.Add((int)slot + 1);
            }

            DeviceLabel("ControllerStatusText").Text = connected.Count > 0
                ? $"XInput controller detected in slot(s): {string.Join(", ", connected)}"
                : "No XInput controller detected. Connect a controller and try again.";
        }
        catch (DllNotFoundException)
        {
            DeviceLabel("ControllerStatusText").Text = "Windows XInput component was not found.";
        }
        catch (EntryPointNotFoundException)
        {
            DeviceLabel("ControllerStatusText").Text = "This Windows XInput version is unavailable.";
        }
        catch (Exception ex)
        {
            DeviceLabel("ControllerStatusText").Text = $"Controller check failed: {ex.Message}";
        }
    }

    [DllImport("xinput1_4.dll", EntryPoint = "XInputGetState", ExactSpelling = true)]
    private static extern uint XInputGetState(uint userIndex, out XInputState state);

    [StructLayout(LayoutKind.Sequential)]
    private struct XInputState
    {
        public uint PacketNumber;
        public XInputGamepad Gamepad;
    }

    [StructLayout(LayoutKind.Sequential)]
    private struct XInputGamepad
    {
        public ushort Buttons;
        public byte LeftTrigger;
        public byte RightTrigger;
        public short ThumbLX;
        public short ThumbLY;
        public short ThumbRX;
        public short ThumbRY;
    }

    private void GameFolderButton_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFolderDialog { Title = "Select a folder" };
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
            else
                MessageBox.Show("Select an existing folder first.", "DMGVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Information);
        }
        catch (Exception ex)
        {
            MessageBox.Show(ex.Message, "DMGVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void PresetCombo_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (_loadingSettings || PresetCombo.SelectedItem is not ComboBoxItem selected) return;
        string preset = selected.Content?.ToString() ?? "DEFAULT";
        foreach (var combo in SettingCombos()) combo.SelectedItem = preset;
        SaveSettings();
    }

    private void Setting_SelectionChanged(object sender, SelectionChangedEventArgs e)
    {
        if (!_loadingSettings) SaveSettings();
    }

    private void SaveSettingsButton_Click(object sender, RoutedEventArgs e)
    {
        SaveSettings();
        FooterText.Text = "SETTINGS SAVED";
        StatusText.Text = "Your preferences have been saved on this PC.";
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
                GameExecutable = _gameExecutable,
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
        catch (Exception ex) { FooterText.Text = "SAVE ERROR"; Debug.WriteLine(ex); }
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
            if (!string.IsNullOrWhiteSpace(settings.GameExecutable) && File.Exists(settings.GameExecutable))
            {
                _gameExecutable = settings.GameExecutable;
                _gameFolder = Path.GetDirectoryName(_gameExecutable) ?? _gameFolder;
            }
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
        catch (Exception ex) { Debug.WriteLine(ex); }
        finally { _loadingSettings = false; }
    }

    private void SelectPreset(string? value)
    {
        string preset = string.IsNullOrWhiteSpace(value) ? "DEFAULT" : value;
        foreach (ComboBoxItem item in PresetCombo.Items)
        {
            if (item.Content?.ToString() == preset) { PresetCombo.SelectedItem = item; return; }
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
        if (e.ButtonState == MouseButtonState.Pressed) DragMove();
    }

    private void CloseButton_Click(object sender, RoutedEventArgs e) => Close();

    private sealed class LauncherSettings
    {
        public string? GameFolder { get; set; }
        public string? GameExecutable { get; set; }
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