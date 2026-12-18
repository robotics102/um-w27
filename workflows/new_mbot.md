---
layout: page
parent: Workflows
title: Getting a New MBot
nav_order: 3
---

# Getting a New MBot
{: .no_toc }

If you've been assigned an MBot for a new project (starting with project 1) there are a few steps you should take to make sure you are set up to code on the new MBot. Follow the steps below.

## Table of contents
{: .no_toc .text-delta }

1. TOC
{:toc}

## Install Dependencies

If you're not the first user of an MBot, the dependencies for this class may already be installed. Read through this section just to make sure.

Connect to your robot via the VSCode remote extension. On the VSCode window for your robot, go to the extensions tab on the left, and look for the CMake Tools extension. If the blue install button says "install on remote" hit the button to install the extension on your MBot. If it says "Uninstall", the extension may have already been installed.

You don't need to install anything else. The projects download the testing framework (Google Test) automatically the first time you build them.

## Use Your Laptop's SSH Key on the Robot (SSH Agent Forwarding)

You do **not** need to generate a new ssh key on the robot. Instead, you can let the robot borrow the ssh key you already set up on your laptop, using a feature called *ssh agent forwarding*. While you are connected to the robot, GitHub sees your laptop's key, so you can clone, pull, and push from the robot. Your key never gets copied onto the robot, and nothing is left behind when you disconnect, which matters since robots are shared between students.

Before you start, make sure you have already set up an ssh key on your laptop and added it to your GitHub account, following the [Setting Up a Repository]({{ '/workflows/setting_up_repo.html' | relative_url }}) guide.

### Step 1: Load Your Key Into the SSH Agent (On Your Laptop)

The ssh agent is a program on your laptop that holds your key and answers requests for it. Check that your key is loaded by running ```ssh-add -l``` in a terminal on your laptop.

- If it prints a line with your key (for example one ending in ```(ED25519)```), you're all set.
- If it prints ```The agent has no identities```, add your key with ```ssh-add ~/.ssh/id_ed25519``` (use the file name of your key if it is different).
- **Mac OS:** run ```ssh-add --apple-use-keychain ~/.ssh/id_ed25519``` instead, so your key is remembered after you restart your computer.
- **Windows:** VSCode connects to the robot using Windows' own ssh, not the one in WSL, so the key needs to be loaded on the Windows side. If you created your key in WSL, copy it to Windows by running ```cp ~/.ssh/id_ed25519* /mnt/c/Users/YOUR_WINDOWS_USERNAME/.ssh/``` in WSL (create the ```.ssh``` folder in Windows first if it doesn't exist). Then open **PowerShell as Administrator** and run the following to start the ssh agent and have it start automatically from now on:

```powershell
Get-Service ssh-agent | Set-Service -StartupType Automatic
Start-Service ssh-agent
```

Finally, open a regular (not Administrator) PowerShell window and run ```ssh-add $env:USERPROFILE\.ssh\id_ed25519``` to load your key.

### Step 2: Turn On Forwarding for Your Robot

In VSCode, open the command palette (```Ctrl+Shift+P```, or ```Cmd+Shift+P``` on Mac OS), run **Remote-SSH: Open SSH Configuration File...**, and pick the config file in your user folder (it ends in ```.ssh/config```). Add an entry for your robot, replacing ```ROBOT_HOSTNAME``` with your robot's hostname or IP address:

```text
Host mbot
    HostName ROBOT_HOSTNAME
    User mbot
    ForwardAgent yes
```

Save the file. If you already have an entry for your robot, just add the ```ForwardAgent yes``` line to it.

### Step 3: Connect and Test

Connect to the robot in VSCode by choosing the ```mbot``` host from the Remote-SSH menu. If you were already connected, close the remote window and reconnect so the new setting takes effect. Then run the following in the terminal on your MBot:

```bash
ssh -T git@github.com
```

If it prints ```Hi YOUR_USERNAME! You've successfully authenticated...```, forwarding works and you can use git with your repository's ssh link on the robot just like on your laptop. Follow the [cloning a repository section]({{ '/workflows/setting_up_repo.html#cloning-the-repository' | relative_url }}) of the Setting Up a Repository guide to get your project onto the robot. Then [set your git name and email](#set-your-git-name-and-email-in-your-repository) in the cloned repository.

If it prints ```Permission denied (publickey)```, check that ```ssh-add -l``` on your laptop lists your key (Step 1), that ```ForwardAgent yes``` is in the entry you connected with (Step 2), and that you reconnected after changing the config. Running ```ssh-add -l``` in the robot's terminal should also list your key; if it doesn't, forwarding isn't turned on.

Only turn on ```ForwardAgent``` for robots you trust, like the course MBots. While you're connected, anyone with administrator access to the robot could use your forwarded key.

## Set Your Git Name and Email in Your Repository

Git labels every commit with a name and email, and GitHub uses the email to link the commit to your account. Your ssh key only lets you push; it doesn't tell git who you are. Since robots are shared, **don't** use ```git config --global``` on the robot, which would label everyone's commits with your name. Instead, set your name and email just for your project's repository.

After cloning your repository onto the robot, ```cd``` into it and run the commands below with appropriate values for ```YOUR_NAME``` and ```YOUR_EMAIL```. Use an email that is added to your GitHub account (you can check under **Settings → Emails** on GitHub).

- ```git config user.name "YOUR_NAME"```
- ```git config user.email "YOUR_EMAIL"```

These settings are saved inside the repository's ```.git``` folder, so they only apply to that repository and are removed when you delete your code from the robot. Run them again any time you clone a fresh copy. You can check what's set with ```git config user.name``` and ```git config user.email```.

## Crediting a Teammate on a Joint Commit

When you and a teammate write code together on one robot, the commit is labeled with only one person's name. To give your teammate credit too, add a ```Co-authored-by``` line at the end of the commit message, with their name and an email linked to their GitHub account:

```bash
git commit -m "Implement wall follower" -m "Co-authored-by: TEAMMATE_NAME <TEAMMATE_EMAIL>"
```

The second ```-m``` puts the line in its own paragraph at the end of the message, which is where GitHub looks for it. GitHub will then show both of you as authors of the commit. To credit more than one teammate, add one ```Co-authored-by``` line for each of them.

If you commit from the Source Control panel in VSCode instead, type your message, press ```Shift+Enter``` twice to leave a blank line, and then type the ```Co-authored-by: TEAMMATE_NAME <TEAMMATE_EMAIL>``` line.

If your teammate keeps their email private on GitHub, use their GitHub-provided ```noreply``` address instead. They can find it under **Settings → Emails** on GitHub; it looks like ```12345678+USERNAME@users.noreply.github.com```.
