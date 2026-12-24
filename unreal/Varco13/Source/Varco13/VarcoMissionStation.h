#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoMission.h"
#include "VarcoMissionStation.generated.h"
class UStaticMeshComponent;
class AVarcoOperator;
UCLASS()
class VARCO13_API AVarcoMissionStation:public AActor{
 GENERATED_BODY()
public:
 AVarcoMissionStation();
 UPROPERTY(VisibleAnywhere) TObjectPtr<UStaticMeshComponent> Mesh;
 UPROPERTY(EditAnywhere) TObjectPtr<AVarcoMission> Mission;
 UPROPERTY(EditAnywhere) EVarcoObjective Stage=EVarcoObjective::Radio;
 UPROPERTY(EditAnywhere) int32 ReceiverId=7;
 bool Interact(AVarcoOperator* Player);
};