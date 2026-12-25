#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "VarcoWaveDirector.generated.h"
class AVarcoInfected;
UCLASS()
class VARCO13_API AVarcoWaveDirector : public AActor {
 GENERATED_BODY()
public:
 UPROPERTY(EditAnywhere,BlueprintReadWrite) TSubclassOf<AVarcoInfected> EnemyClass;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) TArray<TObjectPtr<AActor>> SpawnPoints;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) bool bCoop=false;
 UPROPERTY(BlueprintReadOnly) int32 Wave=0;
 UPROPERTY(BlueprintReadOnly) int32 Remaining=0;
 UPROPERTY(BlueprintReadOnly) bool bGameOver=false;
 UPROPERTY(BlueprintReadOnly) bool bIntermission=false;
 UPROPERTY(BlueprintReadOnly) int32 AliveEnemies=0;
 UFUNCTION(BlueprintCallable) void StartWaves();
 void FinishVictory();
 UPROPERTY(BlueprintReadOnly) bool bVictory=false;
private:
 FTimerHandle Timer;
 TArray<TWeakObjectPtr<AVarcoInfected>> Active;
 int32 BossRemaining=0;
 void BeginWave(); void Step();
};