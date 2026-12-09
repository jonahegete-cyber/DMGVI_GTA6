using Microsoft.Win32;
using System.Diagnostics;
using System.IO;
using System.Windows;

namespace EXEVI_GTA6;

public partial class MainWindow : Window
{
    private string _gameFolder = AppContext.BaseDirectory.TrimEnd(Path.DirectorySeparatorChar);
    private string LayerFolder => Environment.GetEnvironmentVariable("OPENSCARLETT_DIR")
        ?? Path.Combine(AppContext.BaseDirectory, "OpenScarlett");

    public MainWindow()
    {
        InitializeComponent();
        RefreshStatus();
    }

    private bool HasGameConfig => File.Exists(Path.Combine(_gameFolder, "MicrosoftGame.config"));
    private string RunnerPath => Path.Combine(LayerFolder, "tools", "xsl-run");

    private void RefreshStatus()
    {
        bool gameReady = HasGameConfig;
        bool layerReady = File.Exists(RunnerPath);
        GameStatus.Text = gameReady
            ? "MicrosoftGame.config gefunden"
            : "MicrosoftGame.config fehlt im ausgewählten Ordner";
        LayerStatus.Text = layerReady
            ? "OpenScarlett xsl-run gefunden"
            : "OpenScarlett fehlt. Lege den fertig eingerichteten Ordner neben EXEVI_GTA6 oder setze OPENSCARLETT_DIR.";
        StatusText.Text = gameReady && layerReady
            ? "Bereit zur Übergabe an OpenScarlett. Kompatibilität nicht garantiert."
            : "Noch nicht startbereit: Bitte prüfe Spielordner und Kompatibilitäts-Runner.";
        LaunchButton.IsEnabled = gameReady && layerReady;
    }

    private async void LaunchButton_Click(object sender, RoutedEventArgs e)
    {
        RefreshStatus();
        if (!HasGameConfig || !File.Exists(RunnerPath))
        {
            MessageBox.Show("MicrosoftGame.config oder OpenScarlett xsl-run wurde nicht gefunden.",
                "EXEVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        string python = FindOnPath("py.exe") is not null ? "py.exe" : "python.exe";
        if (FindOnPath(python) is null)
        {
            MessageBox.Show("Python 3 wurde nicht gefunden. Bitte Python 3 installieren.",
                "EXEVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }

        try
        {
            LaunchButton.IsEnabled = false;
            StatusText.Text = "OpenScarlett wird gestartet …";
            var start = new ProcessStartInfo
            {
                FileName = python,
                WorkingDirectory = _gameFolder,
                UseShellExecute = false,
                CreateNoWindow = false
            };
            if (python.Equals("py.exe", StringComparison.OrdinalIgnoreCase))
                start.ArgumentList.Add("-3");
            start.ArgumentList.Add(RunnerPath);
            start.ArgumentList.Add(_gameFolder);
            var process = Process.Start(start);
            if (process is null) throw new InvalidOperationException("Der Kompatibilitäts-Runner konnte nicht gestartet werden.");
            StatusText.Text = "OpenScarlett wurde aufgerufen. Weitere Meldungen erscheinen im Runner-Fenster.";
            await Task.Run(() => process.WaitForExit());
            StatusText.Text = $"OpenScarlett wurde beendet (Exit-Code {process.ExitCode}).";
        }
        catch (Exception ex)
        {
            StatusText.Text = "Start fehlgeschlagen.";
            MessageBox.Show(ex.Message, "EXEVI_GTA6 – Fehler", MessageBoxButton.OK, MessageBoxImage.Error);
        }
        finally
        {
            RefreshStatus();
        }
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
        var dialog = new OpenFolderDialog { Title = "GTA-VI-Spielordner auswählen" };
        if (dialog.ShowDialog() == true)
        {
            _gameFolder = dialog.FolderName;
            RefreshStatus();
        }
    }

    private void LayerFolderButton_Click(object sender, RoutedEventArgs e)
    {
        var dialog = new OpenFolderDialog { Title = "OpenScarlett-Ordner auswählen" };
        if (dialog.ShowDialog() == true)
        {
            Environment.SetEnvironmentVariable("OPENSCARLETT_DIR", dialog.FolderName, EnvironmentVariableTarget.Process);
            RefreshStatus();
        }
    }

    private void ExitButton_Click(object sender, RoutedEventArgs e) => Close();

    private void GameFolderButton_Click(object sender, RoutedEventArgs e)
    {
        try { Process.Start(new ProcessStartInfo("explorer.exe", _gameFolder) { UseShellExecute = true }); }
        catch (Exception ex) { MessageBox.Show(ex.Message, "EXEVI_GTA6"); }
    }
}
