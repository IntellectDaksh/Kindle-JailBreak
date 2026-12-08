using System;
using System.IO;
using System.IO.Compression;
using System.Net;
using System.Text.RegularExpressions;
using System.Threading;

namespace KindleSetup
{
    class Program
    {
        private const string KoreaderApi = "https://api.github.com/repos/koreader/koreader/releases/latest";
        private const string TemplateRawUrl = "https://raw.githubusercontent.com/IntellectDaksh/kindle-jailbreak-guide/main/template/index.html";

        static int Main(string[] args)
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            bool skipKoreader = false;
            string customTarget = null;
            string customAppPath = null;

            for (int i = 0; i < args.Length; i++)
            {
                if (args[i] == "--help" || args[i] == "-h")
                {
                    PrintHelp();
                    return 0;
                }
                if (args[i] == "--skip-koreader") skipKoreader = true;
                if (args[i] == "--target" && i + 1 < args.Length) customTarget = args[++i];
                if (args[i] == "--app" && i + 1 < args.Length) customAppPath = args[++i];
            }

            Console.ForegroundColor = ConsoleColor.Cyan;
            Console.WriteLine("=== Kindle Jailbreak USB Auto-Stager (uideas) ===");
            Console.ResetColor();

            string kindleRoot = customTarget ?? WaitForKindleDrive();
            if (string.IsNullOrEmpty(kindleRoot) || !Directory.Exists(kindleRoot))
            {
                Console.ForegroundColor = ConsoleColor.Red;
                Console.WriteLine("[ERR] Kindle directory not found.");
                Console.ResetColor();
                return 1;
            }

            Console.ForegroundColor = ConsoleColor.Green;
            Console.WriteLine("[OK] Kindle detected at: " + kindleRoot);
            Console.ResetColor();

            if (!skipKoreader)
            {
                try
                {
                    InstallKoreader(kindleRoot);
                }
                catch (Exception ex)
                {
                    Console.ForegroundColor = ConsoleColor.Red;
                    Console.WriteLine("[ERR] KOReader install failed: " + ex.Message);
                    Console.ResetColor();
                    return 1;
                }
            }

            InstallCustomApp(kindleRoot, customAppPath);

            Console.ForegroundColor = ConsoleColor.Yellow;
            Console.WriteLine("\nNext steps on your Kindle:");
            Console.WriteLine("  1. Safely eject Kindle from Windows.");
            Console.WriteLine("  2. Keep Airplane Mode ON until OTA update blocker is enabled.");
            Console.WriteLine("  3. Open KUAL -> KOReader (or load documents/custom-app/index.html).");
            Console.ResetColor();

            if (customTarget == null)
            {
                Console.WriteLine("\nPress any key to exit...");
                Console.ReadKey(true);
            }
            return 0;
        }

        static void PrintHelp()
        {
            Console.WriteLine("Usage: kindle-setup.exe [--skip-koreader] [--app <path/to/index.html>] [--target <path>] [--help]");
        }

        static string WaitForKindleDrive()
        {
            Console.WriteLine("Waiting for Kindle USB connection (plug in Kindle with a data cable)...");
            while (true)
            {
                foreach (DriveInfo d in DriveInfo.GetDrives())
                {
                    if (!d.IsReady) continue;
                    string docs = Path.Combine(d.RootDirectory.FullName, "documents");
                    string sys = Path.Combine(d.RootDirectory.FullName, "system");
                    if (Directory.Exists(docs) && Directory.Exists(sys))
                        return d.RootDirectory.FullName;
                }
                Thread.Sleep(2000);
            }
        }

        static void InstallKoreader(string kindleRoot)
        {
            Console.WriteLine("Fetching latest KOReader release...");
            using (var wc = new WebClient())
            {
                wc.Headers.Add("User-Agent", "kindle-jailbreak-guide");
                string json = wc.DownloadString(KoreaderApi);

                Match m = Regex.Match(json, @"""browser_download_url""\s*:\s*""([^""]*koreader-kindlepw2-[^""]*\.zip)""");
                if (!m.Success)
                    m = Regex.Match(json, @"""browser_download_url""\s*:\s*""([^""]*koreader-kindle[^""]*\.zip)""");

                if (!m.Success)
                    throw new Exception("No Kindle zip asset found in latest KOReader release.");

                string url = m.Groups[1].Value;
                string tmpZip = Path.Combine(Path.GetTempPath(), Path.GetFileName(url));

                Console.WriteLine("Downloading " + Path.GetFileName(url) + "...");
                wc.DownloadFile(url, tmpZip);

                Console.WriteLine("Extracting KOReader to " + kindleRoot + "...");
                using (ZipArchive archive = ZipFile.OpenRead(tmpZip))
                {
                    foreach (ZipArchiveEntry entry in archive.Entries)
                    {
                        string destPath = Path.GetFullPath(Path.Combine(kindleRoot, entry.FullName));
                        if (!destPath.StartsWith(Path.GetFullPath(kindleRoot), StringComparison.OrdinalIgnoreCase))
                            continue;

                        if (string.IsNullOrEmpty(entry.Name))
                        {
                            Directory.CreateDirectory(destPath);
                        }
                        else
                        {
                            Directory.CreateDirectory(Path.GetDirectoryName(destPath));
                            entry.ExtractToFile(destPath, true);
                        }
                    }
                }
                File.Delete(tmpZip);
                Console.ForegroundColor = ConsoleColor.Green;
                Console.WriteLine("[OK] KOReader installed.");
                Console.ResetColor();
            }
        }

        static void InstallCustomApp(string kindleRoot, string customAppPath)
        {
            string appDir = Path.Combine(kindleRoot, "documents", "custom-app");
            Directory.CreateDirectory(appDir);
            string destFile = Path.Combine(appDir, "index.html");

            if (!string.IsNullOrEmpty(customAppPath) && File.Exists(customAppPath))
            {
                File.Copy(customAppPath, destFile, true);
                Console.ForegroundColor = ConsoleColor.Green;
                Console.WriteLine("[OK] Custom app copied to " + destFile);
                Console.ResetColor();
                return;
            }

            string localTemplate = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "template", "index.html");
            if (File.Exists(localTemplate))
            {
                File.Copy(localTemplate, destFile, true);
                Console.ForegroundColor = ConsoleColor.Green;
                Console.WriteLine("[OK] Starter E-Ink template copied to " + destFile);
                Console.ResetColor();
                return;
            }

            try
            {
                using (var wc = new WebClient())
                {
                    wc.Headers.Add("User-Agent", "kindle-jailbreak-guide");
                    wc.DownloadFile(TemplateRawUrl, destFile);
                }
                Console.ForegroundColor = ConsoleColor.Green;
                Console.WriteLine("[OK] Starter E-Ink template installed to " + destFile);
                Console.ResetColor();
            }
            catch
            {
                Console.WriteLine("[WARN] Could not download template/index.html. Copy your own HTML app manually.");
            }
        }
    }
}
