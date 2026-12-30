#!/bin/bash
# 使い方: run_device.sh <実機のUDID> build|prepare|record|cleanup
set -u; cd "$(dirname "$0")"; ID="${1:?UDID}"; APP=jp.yamanouchi.InvoiceMaker
run() { rm -rf "$2.xcresult" "$2.att"
  xcodebuild test-without-building -project InvoiceMaker.xcodeproj -scheme Review -destination "id=$ID" -derivedDataPath dd_dev \
    -only-testing:ReviewUITests/ReviewFlowTests/$1 -resultBundlePath "$2.xcresult" > "$2.log" 2>&1
  grep -E "error:|Test Case.*(passed|failed)" "$2.log" | head
  xcrun xcresulttool export attachments --path "$2.xcresult" --output-path "$2.att" > /dev/null; ls "$2.att"/*.mp4; }
uninstall() { xcrun devicectl device uninstall app --device "$ID" "$1" 2>&1 | tail -1; }
case "${2:?段階}" in
  build) xcodebuild build-for-testing -project InvoiceMaker.xcodeproj -scheme Review -destination "id=$ID" -derivedDataPath dd_dev \
      -allowProvisioningUpdates -allowProvisioningDeviceRegistration > dev_build.log 2>&1 && echo BUILD_OK || grep -E "error:" dev_build.log | sort -u | head;;
  prepare) run testA_Prepare dev_prepare; uninstall $APP;;
  record) run testReviewFlow dev_record;;
  cleanup) uninstall $APP; uninstall $APP.ReviewUITests.xctrunner;;
esac
