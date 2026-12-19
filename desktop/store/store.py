#!/usr/bin/env python3
"""UStore native package installer and Android/Windows runtime launcher."""
import shutil, subprocess, sys
from pathlib import Path
from PySide6.QtCore import QObject, Signal, Slot, QProcess, QUrl
from PySide6.QtGui import QGuiApplication
from PySide6.QtQml import QQmlApplicationEngine
QML=Path(__file__).resolve().with_name("Store.qml")
PACKAGES={"chromium":"chromium","files":"thunar","terminal":"xfce4-terminal","gallery":"gthumb","player":"mpv","editor":"mousepad","pdf":"evince","archive":"file-roller","calculator":"gnome-calculator","monitor":"gnome-system-monitor","screenshots":"flameshot","bluetooth":"blueman","audio":"pavucontrol"}
COMMANDS={"chromium":["chromium"],"files":["thunar"],"terminal":["xfce4-terminal"],"gallery":["gthumb"],"player":["mpv"],"editor":["mousepad"],"pdf":["evince"],"archive":["file-roller"],"calculator":["gnome-calculator"],"monitor":["gnome-system-monitor"],"screenshots":["flameshot"],"bluetooth":["blueman-manager"],"audio":["pavucontrol"]}
APPS=[
("chromium","Chromium Browser","Internet","Chromium-based web browser"),
("files","UFiles · File Manager","System","Browse files, USB drives and mounted storage"),
("terminal","UTerminal","Developer","Command-line terminal"),
("gallery","UGallery · Photos","Media","View, organize, crop and rotate photos with gThumb"),
("player","UPlayer · Music & Video","Media","Play common audio and video formats with MPV"),
("editor","Text Editor","Productivity","Edit notes and source files"),
("pdf","PDF Viewer","Productivity","Read PDF documents"),
("archive","Archive Manager","Utilities","Create and open compressed archives"),
("calculator","Calculator","Utilities","Desktop calculator"),
("monitor","System Monitor","System","Inspect processes and resource usage"),
("screenshots","Screenshot Tool","Utilities","Capture screen regions and windows"),
("bluetooth","Bluetooth Manager","System","Pair and manage Bluetooth devices"),
("audio","Audio Controls","System","Manage audio devices and volume")]
class StoreBridge(QObject):
 changed=Signal()
 def __init__(self):
  super().__init__(); self._status="Choose an application."; self._busy=False
  self.process=QProcess(self); self.process.finished.connect(self.finished); self.process.errorOccurred.connect(self.failed)
 @Slot(result='QVariantList')
 def nativeApps(self):
  out=[]
  for ident,name,group,desc in APPS:
   r=subprocess.run(["dpkg-query","-s",PACKAGES[ident]],capture_output=True,text=True)
   out.append({"id":ident,"name":name,"group":group,"description":desc,"installed":r.returncode==0 and "Status: install ok installed" in r.stdout})
  return out
 @Slot(result=str)
 def status(self): return self._status
 @Slot(str)
 def install(self,ident):
  package=PACKAGES.get(ident)
  if not package: self._status="Application is not in the approved package list."
  elif self._busy: self._status="An installation is already running."
  else:
   self._busy=True; self._status="Requesting administrator permission to install "+package+"…"; self.changed.emit()
   self.process.start("pkexec",["apt-get","install","-y",package]); return
  self.changed.emit()
 @Slot(str)
 def launch(self,ident):
  command=COMMANDS.get(ident)
  if not command: self._status="This app cannot be launched from UStore."
  elif not shutil.which(command[0]): self._status="The application is not installed."
  else:
   subprocess.Popen(command,start_new_session=True); self._status="Launching "+ident+"."
  self.changed.emit()
 def finished(self,code,_status):
  self._busy=False; self._status="Installation completed. Refresh UStore to update its status." if code==0 else "Installation failed or was cancelled. Check network, repositories and permissions."; self.changed.emit()
 def failed(self,_error):
  self._busy=False; self._status="Could not start installer. Check PolicyKit/pkexec."; self.changed.emit()
 @Slot()
 def openAndroid(self):
  if not shutil.which("waydroid"): self._status="Waydroid is not installed. Enable the optional Android runtime first."
  else:
   subprocess.Popen(["waydroid","show-full-ui"],start_new_session=True); self._status="Opening Waydroid. Installed apps are managed inside Android."
  self.changed.emit()
 @Slot()
 def runWindowsInstaller(self):
  if not shutil.which("wine"): self._status="Wine is not installed. Enable the optional Windows runtime first."
  else:
   from PySide6.QtWidgets import QFileDialog
   path,_=QFileDialog.getOpenFileName(None,"Choose Windows installer",str(Path.home()),"Windows installers (*.exe *.msi)")
   if path: subprocess.Popen(["wine",path],start_new_session=True); self._status="Launching with Wine; compatibility is not guaranteed."
   else: self._status="No installer selected."
  self.changed.emit()
def main():
 app=QGuiApplication(sys.argv); app.setApplicationName("UStore"); app.setOrganizationName("Upol")
 engine=QQmlApplicationEngine(); bridge=StoreBridge(); engine.rootContext().setContextProperty("storeBridge",bridge)
 engine.load(QUrl.fromLocalFile(str(QML)))
 if not engine.rootObjects(): return 1
 return app.exec()
if __name__=="__main__": raise SystemExit(main())
