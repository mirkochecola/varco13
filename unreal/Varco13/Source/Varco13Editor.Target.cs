using UnrealBuildTool;
public class Varco13EditorTarget : TargetRules {
 public Varco13EditorTarget(TargetInfo Target) : base(Target) {
 Type = TargetType.Editor;
 DefaultBuildSettings = BuildSettingsVersion.V5;
 ExtraModuleNames.Add("Varco13");
 }
}