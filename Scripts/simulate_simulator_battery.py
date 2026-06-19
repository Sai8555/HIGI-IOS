#!/usr/bin/env python3
import os
import sys
import subprocess
import time

def run_command(cmd):
    try:
        result = subprocess.run(cmd, shell=True, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        return result.stdout.strip()
    except subprocess.CalledProcessError as e:
        print(f"Error executing command: {e.stderr.strip()}")
        return None

def get_booted_simulators():
    output = run_command("xcrun simctl list devices")
    if not output:
        return []
    
    booted = []
    for line in output.split('\n'):
        if "(Booted)" in line:
            parts = line.strip().split('(')
            name = parts[0].strip()
            uuid_part = parts[1].split(')')[0].strip()
            booted.append((name, uuid_part))
    return booted

def override_battery(device_uuid, level, state):
    # Overrides the iOS Simulator status bar battery level (0-100) and state (charging, discharging, charged)
    simctl_state = "charging" if state == "charging" else "discharging"
    
    # 1. Override status bar battery display
    run_command(f"xcrun simctl status_bar {device_uuid} override --batteryState {simctl_state} --batteryLevel {level}")
    
    # 2. Override internal hardware battery state
    hw_state = "charging" if state == "charging" else "discharging"
    run_command(f"xcrun simctl io {device_uuid} battery level {level}")
    run_command(f"xcrun simctl io {device_uuid} battery state {hw_state}")
    
    print(f"✓ Simulating Battery: {level}%, State: {state.upper()} on device {device_uuid}")

def main():
    print("====================================================")
    print("       iOS Simulator Battery Alert Tester")
    print("====================================================")
    
    devices = get_booted_simulators()
    if not devices:
        print("❌ No booted simulators found! Please start an iOS Simulator in Xcode first.")
        sys.exit(1)
        
    print("\nBooted Simulators:")
    for idx, (name, uuid) in enumerate(devices):
        print(f"[{idx + 1}] {name} ({uuid})")
        
    selection = 0
    if len(devices) > 1:
        try:
            choice = input(f"\nSelect simulator [1-{len(devices)}]: ")
            selection = int(choice) - 1
        except (ValueError, IndexError):
            print("Invalid selection, using first available.")
            selection = 0
    
    target_device = devices[selection][1]
    target_name = devices[selection][0]
    print(f"\nTargeting: {target_name}")
    
    while True:
        print("\n----------------------------------------------------")
        print("Choose an action:")
        print("1. Simulate Charger Plugged In (Connection Chime)")
        print("2. Simulate Charger Unplugged")
        print("3. Set Custom Battery Level (0-100)")
        print("4. Sweep Charge to Target Alarm (e.g. 78% -> 80%)")
        print("5. Sweep Discharge to Low Warning (e.g. 27% -> 24%)")
        print("6. Reset Simulator Status Bar overrides")
        print("7. Exit")
        print("----------------------------------------------------")
        
        choice = input("Option [1-7]: ").strip()
        
        if choice == '1':
            override_battery(target_device, 75, "charging")
        elif choice == '2':
            override_battery(target_device, 75, "discharging")
        elif choice == '3':
            try:
                lvl = int(input("Enter battery percentage (0-100): ").strip())
                if 0 <= lvl <= 100:
                    state_choice = input("Is charging? (y/n): ").strip().lower()
                    state = "charging" if state_choice == 'y' else "discharging"
                    override_battery(target_device, lvl, state)
                else:
                    print("Out of range. Must be between 0 and 100.")
            except ValueError:
                print("Invalid number.")
        elif choice == '4':
            target_limit = int(input("Enter target charging threshold (default 80): ").strip() or "80")
            print(f"Simulating charge rise up to {target_limit}%...")
            override_battery(target_device, target_limit - 2, "charging")
            time.sleep(1.5)
            override_battery(target_device, target_limit - 1, "charging")
            time.sleep(1.5)
            override_battery(target_device, target_limit, "charging")
            print("Target reached!")
        elif choice == '5':
            low_threshold = int(input("Enter low battery warning threshold (default 25): ").strip() or "25")
            print(f"Simulating battery drop down to {low_threshold}%...")
            override_battery(target_device, low_threshold + 2, "discharging")
            time.sleep(1.5)
            override_battery(target_device, low_threshold + 1, "discharging")
            time.sleep(1.5)
            override_battery(target_device, low_threshold, "discharging")
            print("Warning threshold crossed!")
        elif choice == '6':
            run_command(f"xcrun simctl status_bar {target_device} clear")
            print("✓ Restored default status bar indicators.")
        elif choice == '7' or not choice:
            print("Exiting.")
            break
        else:
            print("Invalid option.")

if __name__ == "__main__":
    main()
