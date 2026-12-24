using UnrealBuildTool;
public class Varco13Target : TargetRules {
 public Varco13Target(TargetInfo Target) : base(Target) {
 Type = TargetType.Game;
 DefaultBuildSettings = BuildSettingsVersion.V5;
 ExtraModuleNames.Add("Varco13");
 }
}