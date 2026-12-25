#pragma once
#include "CoreMinimal.h"
#include "VarcoInfected.h"
#include "VarcoChaser.generated.h"
UCLASS()
class VARCO13_API AVarcoChaser : public AVarcoInfected {
 GENERATED_BODY()
public:
 AVarcoChaser();
 virtual void Tick(float DeltaSeconds) override;
protected:
 virtual void BeginPlay() override;
private:
 UPROPERTY() TObjectPtr<class UStaticMeshComponent> Placeholder;
 UPROPERTY() TObjectPtr<class UAnimSequence> WalkAnim;
 UPROPERTY() TObjectPtr<class UAnimSequence> RunAnim;
 UPROPERTY() TObjectPtr<class UAnimSequence> AttackAnim;
 UPROPERTY() TObjectPtr<class UAnimSequence> IdleAnim;
 UPROPERTY() TObjectPtr<class UAnimSequence> CurrentAnim;
 UPROPERTY() TArray<TObjectPtr<class USoundBase>> AttackSounds;
 void UpdateVisual();
 float AttackCooldown=0;
 float RetargetClock=0;
 float PathClock=0;
 TArray<FVector> Route;
 int32 RouteIndex=0;
 TWeakObjectPtr<class AVarcoOperator> CachedTarget;
};