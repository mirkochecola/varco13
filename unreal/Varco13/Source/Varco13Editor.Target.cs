using UnrealBuildTool;
public class Varco13EditorTarget : TargetRules {
 public Varco13EditorTarget(TargetInfo Target) : base(Target) {
 Type = TargetType.Editor;
 DefaultBuildSettings = BuildSettingsVersion.V8;
 IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_9;
 ExtraModuleNames.Add("Varco13");
 }
}