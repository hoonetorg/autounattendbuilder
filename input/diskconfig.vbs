Option Explicit

Const ForAppending   = 8
Const MIN_DISK_BYTES = 53687091200  ' 50 GB in bytes, stored as double

Dim fso : Set fso = CreateObject("Scripting.FileSystemObject")
Dim shell : Set shell = CreateObject("WScript.Shell")

Dim debugLogPath : debugLogPath = "X:\diskconfig_vbs_debug.log"

Sub LogMessage(msg)
   Dim stream
   Set stream = fso.OpenTextFile(debugLogPath, ForAppending, True)
   stream.WriteLine msg
   stream.Close
End Sub

Function GetDisks()
   Dim exec, line, arr, results
   Set results = CreateObject("Scripting.Dictionary")
   
   ' Make sure wmic exists in WinPE or this will fail
   Set exec = shell.Exec("wmic diskdrive get size,index /format:csv")
   
   Do Until exec.StdOut.AtEndOfStream
       line = Trim(exec.StdOut.ReadLine())
       
       ' Skip header or empty lines
       If line <> "" And InStr(line, "Node") = 0 Then
           arr = Split(line, ",")
           If UBound(arr) >= 2 Then
               Dim idx, sz
               idx = Trim(arr(1))
               
               ' <--- Use CDbl() instead of CLng() to avoid overflow
               sz  = CDbl(Trim(arr(2)))
               
               results.Add results.Count, Array(idx, sz)
           End If
       End If
   Loop

   Set GetDisks = results
End Function

Sub CreateDiskpartScript(targetDisk)
   Dim scriptPath, stream
   scriptPath = "X:\diskpart.txt"
   Set stream = fso.CreateTextFile(scriptPath, True)
   
   stream.WriteLine "SELECT DISK=" & targetDisk
   stream.WriteLine "CLEAN"
   stream.WriteLine "CONVERT GPT"
   stream.WriteLine "CREATE PARTITION EFI SIZE=300"
   stream.WriteLine "FORMAT QUICK FS=FAT32 LABEL=System"
   stream.WriteLine "CREATE PARTITION MSR SIZE=16"
   stream.WriteLine "CREATE PARTITION PRIMARY"
   stream.WriteLine "SHRINK MINIMUM=1000"
   stream.WriteLine "FORMAT QUICK FS=NTFS LABEL=Windows"
   stream.WriteLine "CREATE PARTITION PRIMARY"
   stream.WriteLine "FORMAT QUICK FS=NTFS LABEL=Recovery"
   stream.WriteLine "SET ID=de94bba4-06d1-4d40-a16a-bfd50179d6ac"
   stream.WriteLine "GPT ATTRIBUTES=0x8000000000000001"
   'stream.WriteLine "ACTIVE"
   
   stream.Close
End Sub

Sub Main()
   WScript.Sleep 20000 ' Sleep for 20 seconds
   LogMessage "Starting disk search..."

   Dim disks, key, disk
   Set disks = GetDisks()
   Dim targetDisk : targetDisk = ""
   
   For Each key In disks.Keys
       Dim info, idx, size
       info = disks.Item(key)
       idx  = info(0)
       size = info(1) ' this is a Double
       
       If size >= MIN_DISK_BYTES Then
           targetDisk = idx
           LogMessage "Found disk " & idx & " with size " & size & " bytes"
           Exit For
       End If
   Next

   If targetDisk <> "" Then
       LogMessage "Writing DiskPart script for disk " & targetDisk
       CreateDiskpartScript targetDisk
   Else
       LogMessage "No suitable disk found."
   End If

   LogMessage "Completed at " & Now
   WScript.Sleep 20000 ' Sleep for 20 seconds
End Sub

Call Main

