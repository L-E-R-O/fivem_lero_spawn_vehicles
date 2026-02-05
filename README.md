# 🚗 LERO Spawn Vehicles

> A lightweight and friendly FiveM resource that brings life to your server by spawning realistic vehicles at parking spots! 🎮✨

[![FiveM](https://img.shields.io/badge/FiveM-Resource-blue.svg)](https://fivem.net/)
[![License](https://img.shields.io/badge/license-Open%20Source-green.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.2.0-brightgreen.svg)](fxmanifest.lua)
[![OneSync](https://img.shields.io/badge/OneSync-Required-orange.svg)](https://docs.fivem.net/docs/scripting-reference/onesync/)

## 🌟 What Does It Do?

This resource automatically spawns a variety of vehicles at predefined parking spots when your server starts, creating a more immersive and realistic environment for your players. Think of it as populating your city with parked cars, just like in real life! 

Perfect for roleplay servers that want to add ambient traffic and make the world feel more alive. 🏙️

## ✨ Features

- 🎯 **Smart Spawning** - Automatically places vehicles at configured parking spots
- 🎨 **Random Variety** - Vehicles are randomly selected from a diverse pool and given random colors
- 🔒 **Locked by Default** - All spawned vehicles start locked to prevent unwanted interactions
- 🔄 **Server-Side** - Fully server-side with OneSync support for better performance
- 🛡️ **Collision Detection** - Checks if parking spots are free before spawning
- 🔧 **Easy Configuration** - Simple Lua config file to customize everything
- 🚀 **Optimized** - Minimal resource usage with efficient spawning logic

## 📋 Requirements

- **FiveM Artifact** version 5848 or higher
- **OneSync** enabled on your server (recommended for best performance)
- Basic understanding of FiveM resources

## 📥 Installation

1. **Download** this resource
2. **Extract** the folder to your server's `resources` directory
3. **Rename** the folder to `lero_spawn_vehicles` (or keep the original name)
4. **Add** the following line to your `server.cfg`:
   ```
   ensure lero_spawn_vehicles
   ```
5. **Configure** your parking spots and vehicle pool in `config.lua`
6. **Restart** your server and enjoy! 🎉

## ⚙️ Configuration

Open `config.lua` to customize:

### Parking Spots
Define where vehicles should spawn using `vec4` format (x, y, z, heading):
```lua
Config.ParkingSpots = {
    vec4(658.496704, 197.103302, 94.775146, 65.196854),
    -- Add more spots here!
}
```

### Vehicle Pool
Choose which vehicles can spawn:
```lua
Config.VehiclePool = {
    'blista',
    'asea',
    'baller',
    -- Add your favorite vehicle models!
}
```

The script comes with 100+ pre-configured civilian vehicles including compacts, sedans, SUVs, coupes, muscle cars, motorcycles, and more!

## 🎮 Usage

The resource works automatically! Once installed and configured:

- Vehicles spawn when the server starts
- Vehicles respawn when the resource restarts
- Use console command `respawnvehicles` (server console only) to manually refresh all vehicles

## 💡 Tips & Tricks

- **Finding Coordinates**: Use in-game coordinate getters to find perfect parking spots
- **Vehicle Models**: Check [GTA 5 Vehicle Models List](https://wiki.rage.mp/index.php?title=Vehicles) for available models
- **Performance**: Limit the number of parking spots if you experience performance issues
- **Customization**: Mix different vehicle types for varied parking lots

## 🐛 Troubleshooting

**Vehicles not spawning?**
- Make sure OneSync is enabled in your `server.cfg`
- Check that at least one player is connected if OneSync is disabled
- Verify vehicle models are spelled correctly in `config.lua`

**Vehicles disappearing?**
- Ensure your artifact version is 5848 or higher
- Check server console for error messages

## 🤝 Contributing

Found a bug? Have a cool feature idea? We'd love to hear from you! Feel free to:
- Open an issue
- Submit a pull request
- Share your customizations

## 📜 License

This project is open source and available for everyone to use and modify. Share the love! ❤️

## 👨‍💻 Credits

Created with ❤️ by **LERO**

---

### ⭐ Enjoying this resource?

Give us a star on GitHub! It helps others discover this project and motivates us to keep improving it. Thank you! 🙏

---

*Made for the FiveM community, by the FiveM community* 🎮
