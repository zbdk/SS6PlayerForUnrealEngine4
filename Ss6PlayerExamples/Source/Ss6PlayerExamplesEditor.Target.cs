// Copyright Epic Games, Inc. All Rights Reserved.

using UnrealBuildTool;
using System.Collections.Generic;

public class Ss6PlayerExamplesEditorTarget : TargetRules
{
	public Ss6PlayerExamplesEditorTarget(TargetInfo Target) : base(Target)
	{
		Type = TargetType.Editor;
		DefaultBuildSettings = BuildSettingsVersion.V7;
		IncludeOrderVersion = EngineIncludeOrderVersion.Unreal5_8;
		ExtraModuleNames.AddRange(new string[] { "Ss6PlayerExamples" });

		//bUseUnityBuild = false;
		//bUseSharedPCHs = false;
		//bUsePCHFiles = false;
	}
}
