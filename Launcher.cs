using System;
using System.IO;
using System.Diagnostics;
using System.Windows.Forms;
class VarcoLauncher {
    [STAThread] static int Main(string[] args) {
        try {
            string dir=AppDomain.CurrentDomain.BaseDirectory;
            if(!File.Exists(Path.Combine(dir,"Varco13.pck"))) dir=@"D:\Varco13";
            string engine=@"D:\Godot_v4.6-stable_win64.exe";
            if(!File.Exists(engine) || !File.Exists(Path.Combine(dir,"Varco13.pck"))) throw new FileNotFoundException("Servono Godot 4.6 sul disco D e Varco13.pck nella cartella di gioco.");
            var info=new ProcessStartInfo(engine,"--main-pack \"Varco13.pck\" --log-file \"Varco13.log\"");
            info.WorkingDirectory=dir;
            info.UseShellExecute=false;
            info.EnvironmentVariables.Remove("VARCO_QA");
            if(args.Length==1 && args[0]=="--verifica") {
                info.EnvironmentVariables["VARCO_QA"]=Path.Combine(dir,"prove");
                info.Arguments="--main-pack \"Varco13.pck\" --log-file \"prove/avvio.log\" --position 2050,0 --quit-after 45";
                return Process.Start(info).WaitForExit(55000)?0:2;
            }
            Process.Start(info);
            return 0;
        } catch(Exception e) { MessageBox.Show(e.Message,"Varco 13"); return 1;}
    }
}
