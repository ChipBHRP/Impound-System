# Vehicle Impound System

NOTE: This ReadMe Was Generated Using Ai Cuz I'm To Lazy To Do It Myself, Some Information May Be Incorrect.

A comprehensive vehicle impound system for FiveM servers that allows authorized personnel to temporarily impound vehicles by their license plate.

## Features

- 🚗 **License Plate Based Impounding** - Impound vehicles using their license plate
- ⏰ **Timed Impounds** - Set custom impound durations (1-30 minutes)
- 🔊 **Audio Feedback** - Sound notifications for nearby players when vehicles are impounded
- 🚫 **Automatic Prevention** - Prevents impounded vehicles from being spawned or entered
- 🔄 **Auto-Cleanup** - Automatically releases vehicles when impound time expires
- 👮 **Permission System** - ACE permission-based access control
- 📱 **Real-time Sync** - Client-server synchronization to maintain impound status
- 💬 **RP Integration** - Automatic /me command execution for roleplay

## Dependencies

- [ox_lib](https://github.com/overextended/ox_lib) - Required for notifications and callbacks

## Installation

1. Download the latest release
2. Extract the `impound` folder to your server's `resources` directory
3. Add `ensure impound` to your `server.cfg`
4. Configure permissions in your `server.cfg`:
   ```
   add_ace group.admin command.impound allow
   add_ace group.police command.impound allow
   ```
5. Restart your server

## Configuration

Edit `config.lua` to customize the system:

```lua
Config.MaxImpoundTime = 30        -- Maximum impound time in minutes
Config.CheckInterval = 1000        -- Vehicle check interval in milliseconds
Config.AllowedJobs = {             -- Jobs that can use /impound command
    'police',
    'admin'
}
Config.ImpoundSound = 'CONFIRM_BEEP'              -- Impound sound effect
Config.ImpoundSoundSet = 'HUD_MINI_GAME_SOUNDSET' -- Sound set
Config.SoundRadius = 30.0          -- Radius for impound sound (meters)
```

## Usage

### Commands

#### `/impound [plate] [time]`
Impounds a vehicle by its license plate for a specified duration.

**Parameters:**
- `plate` - Vehicle license plate (e.g., "ABC123")
- `time` - Impound duration in minutes (1-30)

**Examples:**
```
/impound ABC123 15
/impound XYZ789 30
```

### Permissions

The system uses ACE permissions. Grant access using:

```cfg
# For admin group
add_ace group.admin command.impound allow

# For police group
add_ace group.police command.impound allow

# For specific player
add_ace identifier.license:YOUR_LICENSE_HERE command.impound allow
```

## How It Works

1. **Impounding:**
   - Authorized player executes `/impound [plate] [time]`
   - Vehicle is immediately removed from the world
   - Impound status is synchronized across all clients
   - Sound notification plays for nearby players
   - Automatic `/me` action for roleplay

2. **Prevention:**
   - System continuously monitors for impounded vehicles
   - Any attempt to spawn an impounded vehicle results in immediate deletion
   - Players cannot enter impounded vehicles

3. **Release:**
   - Vehicles are automatically released when impound time expires
   - Players receive notification when their vehicle is released
   - System performs periodic cleanup checks

## Features Breakdown

### Server-Side
- Permission validation
- Impound time management
- Automatic cleanup of expired impounds
- Status callbacks for client requests
- Comprehensive logging

### Client-Side
- Real-time vehicle monitoring
- Prevent spawning of impounded vehicles
- Entry prevention system
- Sound notifications
- Periodic sync with server
- Visual notifications using ox_lib

## Troubleshooting

### Vehicle not being deleted
- Ensure ox_lib is installed and started before this resource
- Check server console for permission errors
- Verify the plate matches exactly (case-insensitive)

### No sound playing
- Check if Config.SoundRadius is appropriate for your use case
- Verify the sound files exist in the game
- Ensure players are within the sound radius

### Permission denied
- Verify ACE permissions are properly configured in server.cfg
- Restart the server after adding permissions
- Check the player has the correct group/identifier

## API

### Server-Side Callback

```lua
lib.callback.register('impound:getStatus', function(source, plate)
    -- Returns: isImpounded (boolean), timeLeft (number in minutes)
end)
```

**Usage Example:**
```lua
local isImpounded, timeLeft = lib.callback.await('impound:getStatus', false, 'ABC123')
if isImpounded then
    print('Vehicle is impounded for ' .. timeLeft .. ' more minutes')
end
```

## Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Submit a pull request for improvements

## Credits

**Author:** Chip  
**Version:** 1.0.0

## Changelog

### Version 1.0.0
- Initial release
- Basic impound functionality
- Permission system
- Audio notifications
- Automatic cleanup
- Real-time synchronization