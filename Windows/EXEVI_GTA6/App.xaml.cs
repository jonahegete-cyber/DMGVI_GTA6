using System.IO;
using System.Windows;
using System.Windows.Threading;

namespace EXEVI_GTA6;

public partial class App : Application
{
    private static readonly string LogDirectory = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
        "EXEVI_GTA6", "Logs");

    protected override void OnStartup(StartupEventArgs e)
    {
        base.OnStartup(e);
        DispatcherUnhandledException += OnDispatcherUnhandledException;
        AppDomain.CurrentDomain.UnhandledException += OnDomainUnhandledException;
        TaskScheduler.UnobservedTaskException += OnUnobservedTaskException;

        try
        {
            WriteLog("Application startup started.");
            var window = new MainWindow();
            MainWindow = window;
            window.Show();
            WriteLog("MainWindow created and shown successfully.");
        }
        catch (Exception ex)
        {
            WriteLog("FATAL STARTUP ERROR:\n" + ex);
            MessageBox.Show(
                "EXEVI_GTA6 konnte sein Fenster nicht öffnen.\n\n" +
                ex.Message + "\n\nVollständiger Fehlerbericht:\n" +
                Path.Combine(LogDirectory, "startup.log"),
                "EXEVI_GTA6 - Startfehler",
                MessageBoxButton.OK,
                MessageBoxImage.Error);
            Shutdown(1);
        }
    }

    private void OnDispatcherUnhandledException(object sender, DispatcherUnhandledExceptionEventArgs e)
    {
        WriteLog("UI ERROR:\n" + e.Exception);
        MessageBox.Show(
            "Im Launcher ist ein Fehler aufgetreten:\n\n" + e.Exception.Message +
            "\n\nDetails stehen in startup.log.",
            "EXEVI_GTA6 - Fehler",
            MessageBoxButton.OK,
            MessageBoxImage.Error);
        e.Handled = true;
    }

    private static void OnDomainUnhandledException(object sender, UnhandledExceptionEventArgs e)
    {
        WriteLog("UNHANDLED ERROR:\n" + e.ExceptionObject);
    }

    private static void OnUnobservedTaskException(object? sender, UnobservedTaskExceptionEventArgs e)
    {
        WriteLog("BACKGROUND TASK ERROR:\n" + e.Exception);
        e.SetObserved();
    }

    private static void WriteLog(string message)
    {
        try
        {
            Directory.CreateDirectory(LogDirectory);
            File.AppendAllText(
                Path.Combine(LogDirectory, "startup.log"),
                $"[{DateTime.Now:yyyy-MM-dd HH:mm:ss}] {message}{Environment.NewLine}{Environment.NewLine}");
        }
        catch
        {
            // Logging must never prevent the launcher from opening.
        }
    }
}
