// The trial's tray icon: hovering over it, or clicking it, says which version it is and whether it runs as
// administrator.
using System;
using System.Drawing;
using System.Security.Principal;
using System.Windows.Forms;

public static class TrialTray
{
    [STAThread]
    public static void Main()
    {
        WindowsPrincipal me = new WindowsPrincipal(WindowsIdentity.GetCurrent());
        bool administrator = me.IsInRole(WindowsBuiltInRole.Administrator);
        string text = "update-hub-trial " + Release.Tag + ", " + (administrator ? "AS ADMINISTRATOR" : "not elevated");

        ContextMenuStrip menu = new ContextMenuStrip();
        menu.Items.Add(text).Enabled = false;
        menu.Items.Add("Exit").Click += delegate { Application.Exit(); };
        using (NotifyIcon icon = new NotifyIcon())
        {
            icon.Icon = SystemIcons.Information;
            icon.Text = text;
            icon.ContextMenuStrip = menu;
            icon.Click += delegate { MessageBox.Show(text, "update-hub-trial"); };
            icon.Visible = true;
            Application.Run();
        }
    }
}
