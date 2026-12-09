using System.IO;
using System.Windows;
using System.Windows.Threading;

namespace DMGVI_GTA6;

public partial class App : Application
{
    private static readonly string LogDirectory = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "DMGVI_GTA6", "Logs");

    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        DispatcherUnhandledException += (_, args) =>
        {
            WriteLog("UI ERROR: " + args.Exception);
            MessageBox.Show("Launcher error: " + args.Exception.Message +
                Environment.NewLine + Environment.NewLine + "Details: " +
                Path.Combine(LogDirectory, "startup.log"),
                "DMGVI_GTA6", MessageBoxButton.OK, MessageBoxImage.Error);
            args.Handled = true;
        };
        try
        {
            WriteLog("Startup started.");
            var window = new MainWindow();
            MainWindow = window;
            window.Show();
            WriteLog("Main window shown.");
        }
        catch (Exception ex)
        {
            WriteLog("FATAL STARTUP ERROR: " + ex);
            MessageBox.Show("DMGVI_GTA6 could not open its window." +
                Environment.NewLine + Environment.NewLine + ex.Message +
                Environment.NewLine + Environment.NewLine + "Log: " +
                Path.Combine(LogDirectory, "startup.log"),
                "DMGVI_GTA6 - Startup error", MessageBoxButton.OK, MessageBoxImage.Error);
            Shutdown(1);
        }
    }

    private static void WriteLog(string message)
    {
        try
        {
            Directory.CreateDirectory(LogDirectory);
            File.AppendAllText(Path.Combine(LogDirectory, "startup.log"),
                "[" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "] " +
                message + Environment.NewLine + Environment.NewLine);
        }
        catch { }
    }
}