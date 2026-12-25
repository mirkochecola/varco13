#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoMission.generated.h"
UENUM(BlueprintType)
enum class EVarcoObjective:uint8 { Radio, Receivers, Keeper, RecoverCore, InsertCore, Upload, Pumps, Antenna, Hospital, NBC, Reactor, Evacuation, Complete };
UCLASS()
class VARCO13_API AVarcoMission:public AActor {
 GENERATED_BODY()
public:
 AVarcoMission();
 virtual void Tick(float DeltaSeconds) override;
 UPROPERTY(EditAnywhere) FVector KeeperSpawn=FVector(2600,0,100);
 UPROPERTY(EditAnywhere) FVector UploadLocation=FVector(400,-220,60);
 UPROPERTY(BlueprintReadOnly) bool bUploadStarted=false;
 UPROPERTY(BlueprintReadOnly) bool bEvacStarted=false;
 UPROPERTY(EditAnywhere) FVector EvacLocation=FVector(-2600,180,-540);
 UPROPERTY(BlueprintReadOnly) bool bKeeperSpawned=false;
 UPROPERTY(BlueprintReadOnly) EVarcoObjective Objective=EVarcoObjective::Radio;
 UPROPERTY(BlueprintReadOnly) float HoldProgress=0;
 UPROPERTY(BlueprintReadOnly) TArray<int32> ReceiverOrder;
 UFUNCTION(BlueprintCallable) void Initialize();
 UFUNCTION(BlueprintCallable) bool Advance(EVarcoObjective Expected);
 UFUNCTION(BlueprintCallable) bool Tune(int32 Receiver);
 UFUNCTION(BlueprintCallable) bool UpdateHold(float Seconds,bool bTeamPresent,int32 CompletedWaves);
private: int32 ReceiverIndex=0;
};