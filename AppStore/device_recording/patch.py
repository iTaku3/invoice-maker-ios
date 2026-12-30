p='InvoiceMaker.xcodeproj/project.pbxproj'; t=open(p,encoding='utf8').read()
def ins(marker,new,before=True):
    global t
    assert t.count(marker)==1,(marker,t.count(marker)); t=t.replace(marker,new+marker if before else marker+new)
ins('/* End PBXBuildFile section */','\t\tA10000000000000000000001 = {isa = PBXBuildFile; fileRef = B10000000000000000000001; };\n')
ins('/* End PBXFileReference section */','''\t\tB10000000000000000000001 = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ReviewUITests/ReviewFlowTests.swift; sourceTree = SOURCE_ROOT; };
\t\tB10000000000000000000002 = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; path = ReviewUITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };\n''')
ins('\t\t\t\tD00000000000000000000003 /* Products */,\n\t\t\t);','\t\t\t\tB10000000000000000000001,\n')
ins('\t\t\t\tB00000000000000000000009 /* InvoiceMaker.app */,\n','\t\t\t\tB10000000000000000000002,\n')
ins('/* End PBXNativeTarget section */','''\t\tE10000000000000000000001 = {isa = PBXNativeTarget; buildConfigurationList = F20000000000000000000001; buildPhases = (C10000000000000000000001); buildRules = (); dependencies = (E10000000000000000000002); name = ReviewUITests; productName = ReviewUITests; productReference = B10000000000000000000002; productType = "com.apple.product-type.bundle.ui-testing"; };
\t\tE10000000000000000000002 = {isa = PBXTargetDependency; target = E00000000000000000000001; targetProxy = E10000000000000000000003; };
\t\tE10000000000000000000003 = {isa = PBXContainerItemProxy; containerPortal = E00000000000000000000002; proxyType = 1; remoteGlobalIDString = E00000000000000000000001; remoteInfo = InvoiceMaker; };
\t\tC10000000000000000000001 = {isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = (A10000000000000000000001); runOnlyForDeploymentPostprocessing = 0; };\n''')
ins('\t\t\t\tE00000000000000000000001 /* InvoiceMaker */,\n\t\t\t);\n\t\t};\n/* End PBXProject','\t\t\t\tE10000000000000000000001,\n')
bs='''{CODE_SIGN_STYLE = Automatic; "CODE_SIGNING_ALLOWED[sdk=iphonesimulator*]" = YES; CURRENT_PROJECT_VERSION = 1; GENERATE_INFOPLIST_FILE = YES; MARKETING_VERSION = 1.0; PRODUCT_BUNDLE_IDENTIFIER = jp.yamanouchi.InvoiceMaker.ReviewUITests; PRODUCT_NAME = "$(TARGET_NAME)"; SUPPORTED_PLATFORMS = "iphoneos iphonesimulator"; SWIFT_VERSION = 5.0; TARGETED_DEVICE_FAMILY = 1; TEST_TARGET_NAME = InvoiceMaker; }'''
ins('/* End XCBuildConfiguration section */',f'\t\tF11000000000000000000001 = {{isa = XCBuildConfiguration; buildSettings = {bs}; name = Debug; }};\n\t\tF11000000000000000000002 = {{isa = XCBuildConfiguration; buildSettings = {bs}; name = Release; }};\n')
ins('/* End XCConfigurationList section */','\t\tF20000000000000000000001 = {isa = XCConfigurationList; buildConfigurations = (F11000000000000000000001, F11000000000000000000002); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; };\n')
open(p,'w',encoding='utf8').write(t)
def ref(i,n,b): return f'<BuildableReference BuildableIdentifier="primary" BlueprintIdentifier="{i}" BuildableName="{b}" BlueprintName="{n}" ReferencedContainer="container:InvoiceMaker.xcodeproj"/>'
a=ref('E00000000000000000000001','InvoiceMaker','InvoiceMaker.app'); u=ref('E10000000000000000000001','ReviewUITests','ReviewUITests.xctest')
open('InvoiceMaker.xcodeproj/xcshareddata/xcschemes/Review.xcscheme','w').write(f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion="2630" version="1.7">
<BuildAction parallelizeBuildables="YES" buildImplicitDependencies="YES"><BuildActionEntries>
<BuildActionEntry buildForTesting="YES" buildForRunning="YES" buildForProfiling="YES" buildForArchiving="YES" buildForAnalyzing="YES">{a}</BuildActionEntry>
</BuildActionEntries></BuildAction>
<TestAction buildConfiguration="Release" selectedDebuggerIdentifier="" selectedLauncherIdentifier="Xcode.IDEFoundation.Launcher.PosixSpawn" shouldUseLaunchSchemeArgsEnv="YES" preferredScreenCaptureFormat="screenRecording" systemAttachmentLifetime="keepAlways">
<Testables><TestableReference skipped="NO">{u}</TestableReference></Testables></TestAction>
<LaunchAction buildConfiguration="Release"><BuildableProductRunnable>{a}</BuildableProductRunnable></LaunchAction>
</Scheme>''')
