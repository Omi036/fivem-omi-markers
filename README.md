<br/>
<br/>
<div align="center">
  <h3>Omi's Markers</h3>
  <p align="center">
    A FiveM Resource for managing resources in-game.
    <br />
    <a href="#getting-started">Take a Try</a>
    ·
    <a href="https://github.com/Omi036/fivem-omi-markers/issues">Report Bug</a>
    ·
    <a href="https://github.com/Omi036/fivem-omi-markers/releases/download/WIP/omi_markers.zip">Download</a>
  </p>
</div>

<br/>

## Index
<ol>
    <li>
      <a href="#about">About</a>
    </li>
    <li>
      <a href="#getting-started">Getting Started</a>
      <ul>
          <li><a href="#prerequisites">Prerequisites</a></li>
          <li><a href="#prerequisites">Installation</a></li>
          <li><a href="#configuration">Configuration</a></li>
      </ul>
    </li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#development">Development</a>
    </li>
    <li><a href="#license">License</a></li>
 </ol>

## About
Surprisingly enough, I was unable to find another resource that manages markers, and frustated enough by having to fix many others poor-written resources (even payed ones), I decided to make my own and share it with the community!

With Omi's Markers you can create and manage markers inside the game with a polished UI. It also has integration with QB-Core jobs, while ESX and OX is still a work in progress.

I wanted to focus on making the code fully human, readable, commented and, more importantly, modular and fixable.

It's impossible to make a completely bugless code, but it's very possible to make easy to fix code.

<br/>

## Getting Started

### Prerequisites
None

### Installing
Just as other resources:
1. [Download](https://github.com/Omi036/fivem-omi-markers/releases/download/WIP/omi_markers.zip) this resource.
2. Place it under your `resources` folder
3. Place `ensure omi_markers` in your `server.cfg`

### Configuration
Inside the `config.lua` file, you can change the following configs:
```lua
Config = {}


-- General config
Config.Framework = "auto" -- Possible options: 'qb', 'esx', 'custom'
Config.Lang = "en" -- Language of the resource
Config.MenuCommand = "admin_marker" -- Command name that will be shown


-- Auth for opening the admin panel and managing markers
Config.Auth = "ace" -- Which auth system to use 

Config.AuthBypass = { -- Identifiers that will always have permission
    "license:e52ce42518a06e37ecc71a01a4e5024557b179d4",
    "discord:123456789"
}

Config.AllowedGroups = { -- groups perms allowed to use the panel
    "admin"
}


-- Advanced configuration
Config.CreateTableAutomatically = true -- Whether it should create the db table on its own 
Config.JobRefreshInterval = 3000 -- (ms) How much time has to pass to re-update the job

Config.ScanInterval = 400 -- (ms) How much time has to pass to re-scan for markers
Config.MoveThreshold = 3.0 -- (m) How much distance has to travel to re-scan (independent of ScanInterval)

Config.IdleWaitInterval = 1000 -- (ms) How much time has to wait to draw when no markers are nearby
Config.ActiveWaitInterval = 100 -- (ms) How much time has to pass to check for nearby markers if there are already

Config.Debug = true -- Whether it should output feedback to console
```

<br/>

## Usage
Make sure that you have enough perms, and execute the command you configured in the `config.lua`, which is `/omi_markers` by default.  

That will open the menu on the sidebar.  
The menu is very intuitive, every button does what you think it does.

<br/>

## Development
The whole code is human made: commented, cleaned, refactorised, and optimised; so you are more than welcome to modify the script yourself!

You can create/edit/integrate custom frameworks integration in the client in the `/client/bridges/` folder, but make sure to ensure it in the `fxmanifest.lua` before the `custom.lua` bridge.

You can also manage custom permissions system in `/server/auth.lua`.

If you want to change anything from the db, you can modify `/server/db.lua`

You can also edit/create new languages in the `/lang/` folder.

Finally, if you want to change the style of the code, you can edit the `/web/styles/index.css` (or any of the web files).

If you want to touch anything else or make custom functionality, you are allowed and invited to code your own, I made sure that the code was legible, commented and coherent.

<br/>

## License
*TLDR: You can do anything you want with the code but editing, moving or removing the `LICENSE` file.*

```
MIT License

Copyright (c) 2026 Omi036 <omible@protonmail.com>

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```