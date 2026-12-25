#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "VarcoOperator.generated.h"
class UCameraComponent;
class UVarcoInventory;
class UVarcoSurvival;
class USpotLightComponent;
UCLASS()
class VARCO13_API AVarcoOperator : public ACharacter {
 GENERATED_BODY()
public:
 AVarcoOperator();
 virtual void Tick(float DeltaSeconds) override;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) bool bBodycam=true;
 UPROPERTY(EditAnywhere,BlueprintReadWrite) float BodycamStrength=.65f;
 UPROPERTY(BlueprintReadOnly) bool bAiming=false;
 void StartAim(); void StopAim();
 float BobPhase=0;
 UFUNCTION(BlueprintCallable) bool WithdrawDepotItem(int32 Index);
 UFUNCTION(BlueprintCallable) bool ClaimDepotWallet();
 UFUNCTION(BlueprintPure) TArray<int32> DepotItems() const;
 UFUNCTION(BlueprintPure) int32 DepotWallet() const;
 virtual void SetupPlayerInputComponent(UInputComponent* Input) override;
 UPROPERTY(VisibleAnywhere, BlueprintReadOnly) TObjectPtr<UCameraComponent> Camera;
 UPROPERTY(VisibleAnywhere, BlueprintReadOnly) TObjectPtr<USpotLightComponent> Torch;
 UPROPERTY(BlueprintReadOnly) int32 Ammo=8;
 UPROPERTY(BlueprintReadOnly) int32 Reserve=64;
 UPROPERTY(BlueprintReadOnly) int32 Points=0;
 UPROPERTY(BlueprintReadOnly) float Health=100;
 UPROPERTY(BlueprintReadOnly) float MaxHealth=100;
 UPROPERTY(BlueprintReadOnly) TArray<int32> Perks;
 UFUNCTION(BlueprintCallable) bool BuyPerk(int32 Id);
 UPROPERTY(BlueprintReadOnly) bool bDowned=false;
 virtual float TakeDamage(float Damage, FDamageEvent const& Event, AController* Instigator, AActor* Causer) override;
 void Award(int32 Value);
 void ApplyPowerup(int32 Kind);
 double DoublePointsUntil=0, InstaKillUntil=0;
 bool HasInstaKill() const;
 UPROPERTY(BlueprintReadOnly) int32 GunId=6;
 UPROPERTY(BlueprintReadOnly) int32 FusionLevel=0;
 UFUNCTION(BlueprintCallable) bool UpgradeWeapon();
 float DamageMultiplier() const;
 UFUNCTION(BlueprintCallable) bool EquipWeapon(int32 Id);
 UFUNCTION(BlueprintCallable) bool BuyMysteryWeapon();
 UFUNCTION(BlueprintCallable) bool BuyWallWeapon(int32 Id,int32 Price);
 UFUNCTION(BlueprintCallable) FString WeaponName() const;
 UPROPERTY(VisibleAnywhere,BlueprintReadOnly) TObjectPtr<UVarcoInventory> Inventory;
 UFUNCTION(BlueprintCallable) bool UseItem(int32 Index);
 UPROPERTY(BlueprintReadOnly) float Food=85;
 UPROPERTY(VisibleAnywhere,BlueprintReadOnly) TObjectPtr<UVarcoSurvival> Survival;
 UPROPERTY(BlueprintReadOnly) float Infection=0;
 UPROPERTY(BlueprintReadOnly) float Shield=0;
protected:
 virtual void BeginPlay() override;
private:
 UPROPERTY() TObjectPtr<class USkeletalMeshComponent> FPSArms;
 UPROPERTY() TObjectPtr<class UStaticMeshComponent> FPSWeapon;
 UPROPERTY() TObjectPtr<class USkeletalMeshComponent> FPSDemoWeapon;
 bool bDemoArms=false;
 UPROPERTY() TObjectPtr<class UStaticMeshComponent> FPSGrip;
 UPROPERTY() TArray<TObjectPtr<class UAnimSequence>> FPSAnimations;
 int32 FPSState=INDEX_NONE;
 float VisualKick=0.f;
 double FireVisualUntil=0;
 void UpdateFPS(float Dt);
 UPROPERTY() TObjectPtr<class UStaticMesh> AKVisual;
 UPROPERTY() TObjectPtr<class UStaticMesh> PistolVisual;
 UPROPERTY() TObjectPtr<class UPointLightComponent> MuzzleLight;
 UPROPERTY() TObjectPtr<class USoundBase> RifleShot;
 UPROPERTY() TObjectPtr<class USoundBase> PistolShot;
 void ShotEffects(const FVector& End);
 void Forward(float V); void Right(float V); void Turn(float V); void Look(float V);
 void EndInteract(); void CompleteRevive();
 TWeakObjectPtr<AVarcoOperator> ReviveTarget;
 FTimerHandle ReviveTimer;
 void StartFire(); void StopFire(); void SwitchWeapon(); void Interact(); void Fire(); void Reload(); void FinishReload(); void ToggleTorch(); void Sprint(); void Walk();
 FTimerHandle ReloadTimer, FireTimer;
 int32 OtherGun=INDEX_NONE, OtherAmmo=0, OtherReserve=0, OtherFusionLevel=0;
 int32 ThirdGun=INDEX_NONE, ThirdAmmo=0, ThirdReserve=0, ThirdFusionLevel=0;
 double NextShot=0;
 double LastDamageTime=0;
};