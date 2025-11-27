# PowerShell script to get the foreground window rectangle
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Window {
    [DllImport("user32.dll")]
    public static extern IntPtr GetForegroundWindow();
    
    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);
    
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT {
        public int Left;
        public int Top;
        public int Right;
        public int Bottom;
    }
}
"@

$hwnd = [Window]::GetForegroundWindow()
$rect = New-Object Window+RECT
[Window]::GetWindowRect($hwnd, [ref]$rect) | Out-Null

Write-Output "$($rect.Left),$($rect.Top),$($rect.Right),$($rect.Bottom)"
