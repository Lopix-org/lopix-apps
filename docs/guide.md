# Using Lopix Apps

Launch an app from your desktop menu or use the installed commands below.
If you’re running from source, see the [build and launch targets](../README.md).

## Explorer

Open your home folder with `lopix-explorer "$HOME"`. Press **F3** for two
panes. Click the second pane, press **Ctrl+L** and enter the destination
path. You can now copy a file from one pane with **Ctrl+C** and paste it
into the other with **Ctrl+V**.

Use **Ctrl+F** to search, **Ctrl+H** to show hidden files and **F2** to
rename a selection. **Delete** moves files to Trash. To get one back,
run `lopix-explorer trash:/`, select the file and choose **Restore**.
**Shift+Delete** permanently deletes files after confirmation.

## Lopad

Run `lopix-lopad` to start writing or pass one or more text files on the
command line. Use **Ctrl+G** to jump to a line, **Ctrl+H** to find and
replace, and **Ctrl+Shift+S** to save a separate copy.

If a character won’t fit the original encoding, choose **Show the letter**
to find it or **Save as UTF-8** to keep it. After an interruption, check
recovered tabs and save anything you want to keep. Recovery copies
supplement regular saves.

## Larp

Run `lopix-larp "$HOME"` to start a shell in your home folder. To launch
a program directly, use a command such as `lopix-larp -e top`.

Press **Ctrl+Shift+T** to open a tab and **Ctrl+Tab** to switch tabs.
Use **Ctrl+Shift+C** to copy selected text and **Ctrl+Shift+V** to paste.
**Shift+Page Up** scrolls back through output. **Ctrl+Shift+F** searches it.

## Crisp

Open a local picture, video or song with `lopix-crisp`. Opening a single
file lets you browse its neighbors. Drop several files together to browse
just that selection. Use **Page Up** and **Page Down** to move between
files, **F11** for full screen and **Space** to pause or resume playback.

For silent video, open **Information** with **Ctrl+I**. Codec support
depends on the system’s FFmpeg libraries. Audio also needs a working
PipeWire output. Rotating a picture changes the view only. **Delete**
moves the original file to Trash when available.

## Helix

Run `lopix-helix` and choose **New archive…**. Drop the files you want
to include into the draft. Press **Ctrl+S**, choose ZIP, TAR or TAR.GZ
and confirm the destination. Removing a file from the draft leaves its
original in place.

To unpack an archive, open it with **Ctrl+O**. Select the items to extract
or leave the selection empty for the whole archive. Press **Ctrl+E** and
check the proposed output folder. **Keep both** picks a numbered name
when the destination already exists. Encrypted archives and split volumes
are unsupported.

## Task Manager

Open `lopix-taskmanager` and select **Apps**. Choose an app and press
**Alt+Enter** to inspect its processes. For a machine-wide view, choose
**Overview**, then open **Processor**, **Memory** or **Network** for a
closer look. **Services** lists systemd services and timers.

A dash means a measurement is unavailable. Permissions and driver support
can limit which readings you see. Save your work before ending an app.
