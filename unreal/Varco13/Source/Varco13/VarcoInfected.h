#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "VarcoInfected.generated.h"
class AVarcoOperator;
UCLASS()
class VARCO13_API AVarcoInfected : public ACharacter {
 GENERATED_BODY()
public:
 AVarcoInfected();
 UPROPERTY(BlueprintReadOnly) float Health=85;
 UPROPERTY(BlueprintReadOnly) bool bBoss=false;
 UPROPERTY(BlueprintReadOnly) bool bMissionKeeper=false;
 UPROPERTY(BlueprintReadOnly) bool bDead=false;
 UFUNCTION(BlueprintCallable) void Configure(int32 Wave,int32 Variant,bool Boss);
 void ReceiveShot(AVarcoOperator* Shooter,float Damage,bool bHeadshot);
};