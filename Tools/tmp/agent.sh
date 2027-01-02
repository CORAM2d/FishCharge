swiftc -O -swift-version 5 -parse-as-library -target $(uname -m)-apple-macos13.0 Sources/Shared/Shared.swift Sources/Helper/NativeLimit.swift Tools/tmp/agent.swift -o /tmp/agent || exit 1
echo BEGIN; /tmp/agent; echo "exit $?"; sudo /tmp/agent; echo "exit $?"; sudo defaults read com.apple.smartcharging.topoffprotection; true
