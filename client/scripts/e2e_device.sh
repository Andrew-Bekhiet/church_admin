# Sourced by e2e.sh and e2e_all.sh: picks the device for E2E_PLATFORM (android,
# the default, or ios), resets the app on it and runs Patrol.
#
# iOS uses a dedicated simulator, so wiping the app never touches the dev
# app's data, which shares the bundle id. It is reset without shutting down
# because Simulator.app aborts when a device it is showing gets erased.
#
# Android uses $E2E_ANDROID_SERIAL, or on CI the only connected device, or else
# a dedicated emulator, which is created and booted when missing. Another
# device is never picked locally, $ANDROID_SERIAL included, since the dev app
# shares the package id and every journey uninstalls it.

e2e_platform="${E2E_PLATFORM:-android}"
e2e_device_name="${E2E_DEVICE_NAME:-church-admin-e2e}"
e2e_android_sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Library/Android/sdk}}"
e2e_adb="$(command -v adb || echo "$e2e_android_sdk/platform-tools/adb")"
e2e_backend_ports=(8080 9099 5001 9000 9199)
e2e_boot_timeout_seconds=300

e2e_patrol_pubspec_value() {
  awk -v key="$1:" '/^patrol:/ { in_patrol = 1; next } /^[^ #]/ { in_patrol = 0 }
    in_patrol && $1 == key { print $2; exit }' "$client_dir/pubspec.yaml"
}

e2e_ios_select_device() {
  device="$(xcrun simctl list devices available -j |
    jq -r --arg name "$e2e_device_name" '[.devices[][] | select(.name == $name)][0].udid // empty')"

  if [ -z "$device" ]; then
    local runtime_json runtime device_type
    runtime_json="$(xcrun simctl list runtimes available -j |
      jq -c '[.runtimes[] | select(.platform == "iOS")] | last')"
    runtime="$(jq -r '.identifier' <<<"$runtime_json")"
    device_type="$(jq -r '[.supportedDeviceTypes[] | select(.productFamily == "iPhone")] |
      sort_by(.minRuntimeVersion) | last | .identifier' <<<"$runtime_json")"
    device="$(xcrun simctl create "$e2e_device_name" "$device_type" "$runtime")"
  fi

  local state
  state="$(xcrun simctl list devices -j | jq -r --arg udid "$device" '.devices[][] | select(.udid == $udid) | .state')"
  if [ "$state" != "Booted" ]; then
    xcrun simctl boot "$device"
    xcrun simctl bootstatus "$device" -b >/dev/null
  fi
}

e2e_android_serials() {
  "$e2e_adb" devices | awk 'NR > 1 && $2 == "device" { print $1 }'
}

e2e_android_serial_running_avd() {
  local serial
  for serial in $(e2e_android_serials); do
    if [ "$("$e2e_adb" -s "$serial" emu avd name 2>/dev/null | head -n 1 | tr -d '\r')" = "$1" ]; then
      echo "$serial"
      return
    fi
  done
}

e2e_android_create_avd() {
  local abi image
  case "$(uname -m)" in
    arm64 | aarch64) abi=arm64-v8a ;;
    *) abi=x86_64 ;;
  esac
  image="$(find "$e2e_android_sdk/system-images" -mindepth 3 -maxdepth 3 -type d -name "$abi" |
    sed "s|^$e2e_android_sdk/||" | sort -t / -k 2,2V | tail -n 1)"
  [ -n "$image" ] || { echo "No $abi system image under $e2e_android_sdk/system-images" >&2; exit 1; }

  if [ -z "${JAVA_HOME:-}" ] && ! java -version >/dev/null 2>&1; then
    export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"
  fi

  echo "Creating the $e2e_device_name emulator from $image"
  echo no | "$e2e_android_sdk/cmdline-tools/latest/bin/avdmanager" create avd \
    -n "$e2e_device_name" -k "${image//\//;}" -d pixel_7 >/dev/null
}

e2e_android_boot_avd() {
  "$e2e_android_sdk/emulator/emulator" -list-avds | grep -qx "$e2e_device_name" || e2e_android_create_avd

  nohup "$e2e_android_sdk/emulator/emulator" -avd "$e2e_device_name" -no-snapshot-save -no-boot-anim \
    >"${TMPDIR:-/tmp}/$e2e_device_name-emulator.log" 2>&1 &

  local deadline=$((SECONDS + e2e_boot_timeout_seconds))
  until device="$(e2e_android_serial_running_avd "$e2e_device_name")" && [ -n "$device" ]; do
    if [ "$SECONDS" -gt "$deadline" ]; then
      echo "The $e2e_device_name emulator did not start in ${e2e_boot_timeout_seconds}s" >&2
      exit 1
    fi
    sleep 2
  done
}

e2e_android_wait_for_boot() {
  local deadline=$((SECONDS + e2e_boot_timeout_seconds))
  until [ "$("$e2e_adb" -s "$device" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ]; do
    if [ "$SECONDS" -gt "$deadline" ]; then
      echo "$device did not finish booting in ${e2e_boot_timeout_seconds}s" >&2
      exit 1
    fi
    sleep 2
  done
}

e2e_android_select_device() {
  e2e_android_pick_device
  e2e_android_wait_for_boot
}

e2e_android_pick_device() {
  if [ -n "${E2E_ANDROID_SERIAL:-}" ]; then
    device="$E2E_ANDROID_SERIAL"
    return
  fi

  device="$(e2e_android_serial_running_avd "$e2e_device_name")"
  [ -n "$device" ] && return

  local serials
  serials="$(e2e_android_serials)"
  if [ -n "${CI:-}" ] && [ "$(wc -l <<<"$serials")" -eq 1 ] && [ -n "$serials" ]; then
    device="$serials"
    return
  fi

  e2e_android_boot_avd
}

e2e_select_device() {
  case "$e2e_platform" in
    ios) e2e_ios_select_device ;;
    android) e2e_android_select_device ;;
    *) echo "E2E_PLATFORM must be ios or android, not $e2e_platform" >&2; exit 64 ;;
  esac
}

e2e_reset_app() {
  case "$e2e_platform" in
    ios)
      xcrun simctl uninstall "$device" "$(e2e_patrol_pubspec_value bundle_id)" || true
      xcrun simctl keychain "$device" reset
      ;;
    android)
      "$e2e_adb" -s "$device" uninstall "$(e2e_patrol_pubspec_value package_name)" >/dev/null 2>&1 || true
      local port
      for port in "${e2e_backend_ports[@]}"; do
        "$e2e_adb" -s "$device" reverse "tcp:$port" "tcp:$port" >/dev/null
      done
      ;;
  esac
}

e2e_patrol() {
  (
    cd "$client_dir"
    E2E_GOOGLE_SERVICES_JSON="$client_dir/android/app/google-services.e2e.json" \
      PATROL_FLUTTER_COMMAND="${PATROL_FLUTTER_COMMAND:-fvm flutter}" \
      "${PATROL:-$HOME/.pub-cache/bin/patrol}" "$@" --dart-define-from-file e2e.env
  )
}
