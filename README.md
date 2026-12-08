# MC Server Script
A shell/bash script to automate the proccess of creating a modded minecraft server using [mrpack4server](https://github.com/Patbox/mrpack4server).

## Credits
- [mrpack4server](https://github.com/Patbox/mrpack4server): A tool to easily install and load mrpack/modrinth based modpacks.
- [curseforge-to-modrinth-cli](https://github.com/Arimodu/curseforge-to-modrinth-cli): CLI tool to convert CurseForge modpacks (`.zip`) to Modrinth format (`.mrpack`).

## Usage
Download the script and cd into the project:
```zsh
git clone https://github.com/ElGeroIngles/mc-server-script.git
cd mc-server-script
```
Then, drop your `.mrpack` file inside this folder and rename it to `local.mrpack`.
### Linux/Mac
After that, give the script permissions and run it:
```zsh
chmod +x init.sh
./init.sh
```
### Windows
Or in Windows, just run it from the terminal or double click the `.bat` file:
```bash
init.bat
```

> [!WARNING]
> When downloading all of the mods/datapacks for the server, it is possible that `mrpack4server` can't found/download certain projects.
> If that's your case, please download the remaining projects manually.

## How It Works
1. The script looks for any `local.mrpack` modpack in the directory that is located.
2. If it didn't found any `local.mrpack` modpack, it looks for curseforge modpacks (`.zip`), and if it founds one, it converts it into a modrinth modpack.
3. Then, the user is asked what version of `mrpack4server` should be installed, and installs it.
4. After that, the user gets to configure how much RAM to allocate and if it agrees to the EULA.
5. If everything worked fine, it starts the Minecraft server.

## To-Do:
* [x] Add support for CurseForge modpacks using [cursetomod](https://github.com/Arimodu/curseforge-to-modrinth-cli)
* [x] Add a default RAM allocation
* [ ] Option for the download menu to download the recommended server jar depending of the version of minecraft used in the modpack
* [ ] Make so the `.mrpack` doesn't need to be named `local.mrpack`
* [ ] Automatically uses the version of java required for the server

## Bug Report/Suggestions
If you have found any bugs or have any suggestion, please create an issue [here](https://github.com/ElGeroIngles/mc-server-script/issues).

## Links
<div align="center"><center>

[![youtube-plural](https://cdn.jsdelivr.net/npm/@intergrav/devins-badges@3/assets/cozy/social/youtube-singular_vector.svg)](https://www.youtube.com/@elgeroingles)
[![discord-plural](https://cdn.jsdelivr.net/npm/@intergrav/devins-badges@3/assets/cozy/social/discord-singular_vector.svg)](https://discord.gg/4pYjW9btNc)
[![modrinth](https://cdn.jsdelivr.net/npm/@intergrav/devins-badges@3/assets/cozy/available/modrinth_vector.svg)](https://modrinth.com/user/ElGeroIngles)
[![patreon-plural](https://cdn.jsdelivr.net/npm/@intergrav/devins-badges@3/assets/cozy/donate/patreon-singular_vector.svg)](https://www.patreon.com/EclipseStudios447)
[![curseforge](https://cdn.jsdelivr.net/npm/@intergrav/devins-badges@3/assets/cozy/available/curseforge_vector.svg)](https://www.curseforge.com/members/elgeroingles/projects)
[![planet_minecraft](https://gist.githubusercontent.com/ElGeroIngles/860767aa976892908afff9f2c4b9648f/raw/eda5e7344a38837c32e34a1c0f8a4de180d38d5c/planet_minecraft_cozy.svg)](https://www.planetminecraft.com/member/elgeroingles/)

</center></div>
