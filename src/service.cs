// The trial's Windows service: it answers every request on 127.0.0.1:48791 with its version, and does nothing else.
using System;
using System.IO;
using System.Net;
using System.Net.Sockets;
using System.ServiceProcess;
using System.Text;
using System.Threading;

public class TrialService : ServiceBase
{
    private TcpListener listener;

    public TrialService()
    {
        ServiceName = "UpdateHubTrial";
    }

    protected override void OnStart(string[] args)
    {
        listener = new TcpListener(IPAddress.Loopback, 48791);
        listener.Start();
        Thread thread = new Thread(Serve);
        thread.IsBackground = true;
        thread.Start();
    }

    protected override void OnStop()
    {
        listener.Stop();
    }

    private void Serve()
    {
        while (true)
        {
            TcpClient client;
            try
            {
                client = listener.AcceptTcpClient();
            }
            catch (Exception)
            {
                return; // stopped
            }
            try
            {
                Answer(client);
            }
            catch (Exception)
            {
                // that client is gone; the next one is answered
            }
            finally
            {
                client.Close();
            }
        }
    }

    private static void Answer(TcpClient client)
    {
        client.ReceiveTimeout = 2000;
        client.SendTimeout = 2000;
        NetworkStream stream = client.GetStream();
        StreamReader reader = new StreamReader(stream, Encoding.ASCII);
        string line;
        do
        {
            line = reader.ReadLine();
        }
        while (!string.IsNullOrEmpty(line));
        string body = "update-hub-trial " + Release.Tag;
        string head = "HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\nContent-Length: " + body.Length
            + "\r\nConnection: close\r\n\r\n";
        byte[] bytes = Encoding.ASCII.GetBytes(head + body);
        stream.Write(bytes, 0, bytes.Length);
        stream.Flush();
    }

    public static void Main()
    {
        ServiceBase.Run(new TrialService());
    }
}
