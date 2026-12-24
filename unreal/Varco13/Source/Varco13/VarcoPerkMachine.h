#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoPerkMachine.generated.h"
class UStaticMeshComponent;
class AVarcoPowerSwitch;
class AVarcoOperator;
UCLASS()
class VARCO13_API AVarcoPerkMachine:public AActor{
 GENERATED_BODY()
public:
 AVarcoPerkMachine();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Mesh;
 UPROPERTY(EditAnywhere) int32 PerkId=11;
 UPROPERTY(EditAnywhere) TObjectPtr<AVarcoPowerSwitch> Power;
 bool Purchase(AVarcoOperator* Player);
};