#include "VarcoOperator.h"
#include "Components/PointLightComponent.h"
#include "Sound/SoundBase.h"
#include "DrawDebugHelpers.h"
#include "Components/SkeletalMeshComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/SkeletalMesh.h"
#include "Engine/StaticMesh.h"
#include "Animation/AnimSequence.h"
#include "VarcoEconomy.h"
#include "VarcoInventory.h"
#include "VarcoSaveGame.h"
#include "VarcoWaveDirector.h"
#include "GameFramework/PlayerController.h"
#include "VarcoSurvival.h"
#include "VarcoGate.h"
#include "VarcoWallWeapon.h"
#include "VarcoFusionStation.h"
#include "VarcoPowerSwitch.h"
#include "VarcoPerkMachine.h"
#include "VarcoNBCStation.h"
#include "VarcoMissionStation.h"
#include "VarcoMysteryBox.h"
#include "VarcoInfected.h"
#include "Camera/CameraComponent.h"
#include "Components/SpotLightComponent.h"
#include "Components/InputComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Engine/World.h"
#include "Engine/DamageEvents.h"
#include "EngineUtils.h"
#include "TimerManager.h"
#include "Kismet/GameplayStatics.h"
AVarcoOperator::AVarcoOperator(){
 PrimaryActorTick.bCanEverTick=true;
 Survival=CreateDefaultSubobject<UVarcoSurvival>(TEXT("Survival"));
 Inventory=CreateDefaultSubobject<UVarcoInventory>(TEXT("Inventory"));
 Camera=CreateDefaultSubobject<UCameraComponent>(TEXT("Camera"));
 Camera->SetupAttachment(GetRootComponent()); Camera->SetRelativeLocation(FVector(0,0,64)); Camera->bUsePawnControlRotation=true;
 FPSArms=CreateDefaultSubobject<USkeletalMeshComponent>(TEXT("FPSArms"));
 FPSArms->SetupAttachment(Camera);FPSArms->SetOnlyOwnerSee(true);FPSArms->SetCollisionEnabled(ECollisionEnabled::NoCollision);FPSArms->SetCastShadow(false);FPSArms->VisibilityBasedAnimTickOption=EVisibilityBasedAnimTickOption::AlwaysTickPoseAndRefreshBones;FPSArms->bUseAttachParentBound=false;FPSArms->SetBoundsScale(3.f);
 FPSWeapon=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("FPSWeapon"));
 FPSWeapon->SetupAttachment(Camera);FPSWeapon->SetOnlyOwnerSee(true);FPSWeapon->SetCollisionEnabled(ECollisionEnabled::NoCollision);FPSWeapon->SetCastShadow(false);
 FPSDemoWeapon=CreateDefaultSubobject<USkeletalMeshComponent>(TEXT("FPSDemoWeapon"));
 FPSDemoWeapon->SetupAttachment(Camera);FPSDemoWeapon->SetOnlyOwnerSee(true);FPSDemoWeapon->SetCollisionEnabled(ECollisionEnabled::NoCollision);FPSDemoWeapon->SetCastShadow(false);
 FPSGrip=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("FPSGrip"));
 FPSGrip->SetupAttachment(FPSWeapon);FPSGrip->SetOnlyOwnerSee(true);FPSGrip->SetCollisionEnabled(ECollisionEnabled::NoCollision);FPSGrip->SetCastShadow(false);
 MuzzleLight=CreateDefaultSubobject<UPointLightComponent>(TEXT("MuzzleLight"));
 MuzzleLight->SetupAttachment(Camera);MuzzleLight->SetRelativeLocation(FVector(65,10,-10));MuzzleLight->SetIntensity(1800.f);MuzzleLight->SetAttenuationRadius(350.f);MuzzleLight->SetLightColor(FLinearColor(1.f,.55f,.15f));MuzzleLight->SetCastShadows(false);MuzzleLight->SetVisibility(false);
 Torch=CreateDefaultSubobject<USpotLightComponent>(TEXT("Torch")); Torch->SetupAttachment(Camera); Torch->SetVisibility(false); Torch->SetIntensity(2500); Torch->SetAttenuationRadius(1800);
 GetCharacterMovement()->MaxWalkSpeed=412;
}
void AVarcoOperator::SetupPlayerInputComponent(UInputComponent* I){
 Super::SetupPlayerInputComponent(I);
 I->BindAxis("Forward",this,&AVarcoOperator::Forward); I->BindAxis("Right",this,&AVarcoOperator::Right);
 I->BindAxis("Turn",this,&AVarcoOperator::Turn); I->BindAxis("Look",this,&AVarcoOperator::Look);
 I->BindAction("Interact",IE_Pressed,this,&AVarcoOperator::Interact); I->BindAction("Interact",IE_Released,this,&AVarcoOperator::EndInteract);
 I->BindAction("Fire",IE_Pressed,this,&AVarcoOperator::StartFire); I->BindAction("Fire",IE_Released,this,&AVarcoOperator::StopFire); I->BindAction("SwitchWeapon",IE_Pressed,this,&AVarcoOperator::SwitchWeapon); I->BindAction("Reload",IE_Pressed,this,&AVarcoOperator::Reload);
 I->BindAction("Aim",IE_Pressed,this,&AVarcoOperator::StartAim); I->BindAction("Aim",IE_Released,this,&AVarcoOperator::StopAim);
 I->BindAction("Torch",IE_Pressed,this,&AVarcoOperator::ToggleTorch);
 I->BindAction("Jump",IE_Pressed,this,&ACharacter::Jump); I->BindAction("Jump",IE_Released,this,&ACharacter::StopJumping);
 I->BindAction("Sprint",IE_Pressed,this,&AVarcoOperator::Sprint); I->BindAction("Sprint",IE_Released,this,&AVarcoOperator::Walk);
}
void AVarcoOperator::Forward(float V){if(!bDowned) AddMovementInput(GetActorForwardVector(),V);}
void AVarcoOperator::Right(float V){if(!bDowned) AddMovementInput(GetActorRightVector(),V);}
void AVarcoOperator::Turn(float V){AddControllerYawInput(V);}
void AVarcoOperator::Look(float V){AddControllerPitchInput(V);}
void AVarcoOperator::Sprint(){StopAim();GetCharacterMovement()->MaxWalkSpeed=Perks.Contains(12)?746:642;}
void AVarcoOperator::Walk(){GetCharacterMovement()->MaxWalkSpeed=412;}
void AVarcoOperator::ToggleTorch(){Torch->ToggleVisibility();}
void AVarcoOperator::Fire(){
 if(bDowned || GetWorldTimerManager().IsTimerActive(ReloadTimer) || GetWorld()->GetTimeSeconds()<NextShot)return;
 if(Ammo<=0){Reload();return;}
 VisualKick=1.f;FireVisualUntil=GetWorld()->GetTimeSeconds()+.16;
 --Ammo; NextShot=GetWorld()->GetTimeSeconds()+UVarcoEconomy::Weapon(GunId).Interval;
 FHitResult Hit; FCollisionQueryParams Params; Params.AddIgnoredActor(this);
 const FVector Start=Camera->GetComponentLocation();
 const FVector ShotDirection=Camera->GetForwardVector();
 const float Kick[]={.65f,.4f,2.4f,1.05f,.85f,.55f,1.2f,1.8f};
 const float Recoil=Kick[FMath::Clamp(GunId,0,7)];
 AddControllerPitchInput(-Recoil);AddControllerYawInput(FMath::FRandRange(-Recoil*.35f,Recoil*.35f));
 if(GunId==7){
 const FVector End=Start+ShotDirection*1800.f;
 const bool bHit=GetWorld()->LineTraceSingleByChannel(Hit,Start,End,ECC_Visibility,Params);
 const FVector Center=bHit?Hit.ImpactPoint:End;
 ShotEffects(Center);
 TArray<TWeakObjectPtr<AVarcoInfected>> Targets;
 for(TActorIterator<AVarcoInfected> It(GetWorld());It;++It)if(!It->bDead&&FVector::DistSquared(It->GetActorLocation(),Center)<=FMath::Square(450.f))Targets.Add(*It);
 for(auto& Target:Targets)if(auto* E=Target.Get()){
 FHitResult Cover;FCollisionQueryParams Check;Check.AddIgnoredActor(this);Check.AddIgnoredActor(E);
 if(!GetWorld()->LineTraceSingleByChannel(Cover,Center-ShotDirection*5.f,E->GetActorLocation(),ECC_Visibility,Check))
 E->ReceiveShot(this,650.f*DamageMultiplier(),false);
 }
 return;
 }
 const bool bImpact=GetWorld()->LineTraceSingleByChannel(Hit,Start,Start+ShotDirection*6400,ECC_Visibility,Params);
 ShotEffects(bImpact?Hit.ImpactPoint:Start+ShotDirection*6400.f);
 if(bImpact){
 if(AVarcoInfected* Enemy=Cast<AVarcoInfected>(Hit.GetActor())) {const bool bHeadshot=Hit.ImpactPoint.Z>Enemy->GetActorLocation().Z+45.f;Enemy->ReceiveShot(this,UVarcoEconomy::Weapon(GunId).Damage*DamageMultiplier(),bHeadshot);}
 }
}
void AVarcoOperator::Reload(){if(!bDowned && Ammo<UVarcoEconomy::Weapon(GunId).Magazine && Reserve>0 && !GetWorldTimerManager().IsTimerActive(ReloadTimer))GetWorldTimerManager().SetTimer(ReloadTimer,this,&AVarcoOperator::FinishReload,UVarcoEconomy::Weapon(GunId).Reload/((Perks.Contains(12)?1.6f:1.f)*(Perks.Contains(19)?1.4f:1.f)),false);}
void AVarcoOperator::FinishReload(){if(bDowned)return; int32 N=FMath::Min(UVarcoEconomy::Weapon(GunId).Magazine-Ammo,Reserve); Ammo+=N; Reserve-=N;}
void AVarcoOperator::Award(int32 Value){Points+=Value*(GetWorld()->GetTimeSeconds()<DoublePointsUntil?2:1);}
bool AVarcoOperator::HasInstaKill() const{return GetWorld()->GetTimeSeconds()<InstaKillUntil;}
void AVarcoOperator::ApplyPowerup(int32 Kind){if(bDowned)return;const double Now=GetWorld()->GetTimeSeconds();if(Kind==0){Ammo=UVarcoEconomy::Weapon(GunId).Magazine;Reserve=GunId==7?12:Ammo*4;if(OtherGun>=0){OtherAmmo=UVarcoEconomy::Weapon(OtherGun).Magazine;OtherReserve=OtherGun==7?12:OtherAmmo*4;}}else if(Kind==1)DoublePointsUntil=Now+30;else if(Kind==2)InstaKillUntil=Now+20;}
float AVarcoOperator::TakeDamage(float Damage, FDamageEvent const& Event,AController* EventInstigator,AActor* Causer){
 if(bDowned)return 0; float Incoming=FMath::Max(0.f,Damage);if(Perks.Contains(21)&&Event.IsOfType(FRadialDamageEvent::ClassID))Incoming*=.5f; float Absorbed=FMath::Min(Shield,Incoming); Shield-=Absorbed;if(Incoming>0)LastDamageTime=GetWorld()->GetTimeSeconds(); float Applied=FMath::Clamp(Incoming-Absorbed,0.f,Health); Health-=Applied; if(Health<=0){bDowned=true;Perks.Reset();ThirdGun=INDEX_NONE;ThirdAmmo=ThirdReserve=ThirdFusionLevel=0;MaxHealth=100;Walk();EndInteract();StopFire();GetWorldTimerManager().ClearTimer(ReloadTimer);GetCharacterMovement()->DisableMovement();}return Applied;
}
void AVarcoOperator::Interact(){
 if(bDowned)return;
 for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It){auto* Ally=*It; if(Ally!=this && Ally->bDowned && FVector::DistSquared(GetActorLocation(),Ally->GetActorLocation())<FMath::Square(180.f)){ReviveTarget=Ally;GetWorldTimerManager().SetTimer(ReviveTimer,this,&AVarcoOperator::CompleteRevive,Perks.Contains(20)?1.5f:3.f,false);return;}}
 FHitResult Hit; FCollisionQueryParams Params;Params.AddIgnoredActor(this);
 FVector Start=Camera->GetComponentLocation();
 if(GetWorld()->LineTraceSingleByChannel(Hit,Start,Start+Camera->GetForwardVector()*250,ECC_Visibility,Params))
 {if(auto* Gate=Cast<AVarcoGate>(Hit.GetActor()))Gate->Purchase(this); else if(auto* Rack=Cast<AVarcoWallWeapon>(Hit.GetActor()))Rack->Purchase(this);else if(Cast<AVarcoMysteryBox>(Hit.GetActor()))BuyMysteryWeapon();else if(auto* Fusion=Cast<AVarcoFusionStation>(Hit.GetActor()))Fusion->Purchase(this);else if(auto* Panel=Cast<AVarcoPowerSwitch>(Hit.GetActor()))Panel->Activate();else if(auto* Machine=Cast<AVarcoPerkMachine>(Hit.GetActor()))Machine->Purchase(this);else if(auto* Locker=Cast<AVarcoNBCStation>(Hit.GetActor()))Locker->Equip(this);else if(auto* Station=Cast<AVarcoMissionStation>(Hit.GetActor()))Station->Interact(this);}
}
bool AVarcoOperator::UseItem(int32 Index){
 if(bDowned||!Inventory||!Inventory->Items.IsValidIndex(Index))return false;
 switch(Inventory->Items[Index].Id){
 case 0: if(Health>=MaxHealth)return false;Health=FMath::Min(MaxHealth,Health+35);break;
 case 1: Health=FMath::Min(MaxHealth,Health+20);break;
 case 2: Food=FMath::Min(100.f,Food+50);break;
 case 3: Reserve+=40;break;
 case 4: Infection=FMath::Max(0.f,Infection-60);break;
 case 5: Shield=55;break;
 case 8: if(Health>=MaxHealth)return false;Health=FMath::Min(MaxHealth,Health+90);break;
 default:return false;
 }return Inventory->RemoveItem(Index);
}

FString AVarcoOperator::WeaponName() const{return UVarcoEconomy::Weapon(GunId).Name+(FusionLevel>0?FString::Printf(TEXT(" +%d"),FusionLevel):FString());}
bool AVarcoOperator::EquipWeapon(int32 Id){
 if(bDowned||Id<0||Id>=8)return false;
 GetWorldTimerManager().ClearTimer(ReloadTimer);
 auto Stats=UVarcoEconomy::Weapon(Id);
 if(GunId==Id){Reserve+=Stats.Magazine*3;return true;}
 StopFire(); if(OtherGun==INDEX_NONE){OtherGun=GunId;OtherAmmo=Ammo;OtherReserve=Reserve;OtherFusionLevel=FusionLevel;} else if(OtherGun==Id){Swap(GunId,OtherGun);Swap(Ammo,OtherAmmo);Swap(Reserve,OtherReserve);Swap(FusionLevel,OtherFusionLevel);return true;} else if(ThirdGun==Id){Swap(GunId,ThirdGun);Swap(Ammo,ThirdAmmo);Swap(Reserve,ThirdReserve);Swap(FusionLevel,ThirdFusionLevel);return true;}else if(Perks.Contains(18)&&ThirdGun==INDEX_NONE){ThirdGun=GunId;ThirdAmmo=Ammo;ThirdReserve=Reserve;ThirdFusionLevel=FusionLevel;} GunId=Id;FusionLevel=0;Ammo=Stats.Magazine;Reserve=Id==7?12:Stats.Magazine*4;return true;
}
bool AVarcoOperator::BuyMysteryWeapon(){
 if(bDowned||Points<950)return false;
 Points-=950;int32 Id=UVarcoEconomy::RollMysteryBox();
 return Id>=0 && EquipWeapon(Id);
}

void AVarcoOperator::StartFire(){
 Fire(); if(!bDowned && GunId!=2 && GunId!=6 && GunId!=7)GetWorldTimerManager().SetTimer(FireTimer,this,&AVarcoOperator::Fire,UVarcoEconomy::Weapon(GunId).Interval,true);
}
void AVarcoOperator::StopFire(){GetWorldTimerManager().ClearTimer(FireTimer);}
void AVarcoOperator::SwitchWeapon(){
 if(bDowned||OtherGun==INDEX_NONE)return;
 StopFire();GetWorldTimerManager().ClearTimer(ReloadTimer);
 Swap(GunId,OtherGun);Swap(Ammo,OtherAmmo);Swap(Reserve,OtherReserve);Swap(FusionLevel,OtherFusionLevel);
 if(ThirdGun!=INDEX_NONE){Swap(OtherGun,ThirdGun);Swap(OtherAmmo,ThirdAmmo);Swap(OtherReserve,ThirdReserve);Swap(OtherFusionLevel,ThirdFusionLevel);}
}

void AVarcoOperator::EndInteract(){GetWorldTimerManager().ClearTimer(ReviveTimer);ReviveTarget.Reset();}
void AVarcoOperator::CompleteRevive(){
 auto* Ally=ReviveTarget.Get();
 if(!bDowned && IsValid(Ally) && Ally->bDowned && FVector::DistSquared(GetActorLocation(),Ally->GetActorLocation())<=FMath::Square(180.f)){
 Ally->bDowned=false;Ally->Health=50;Ally->GetCharacterMovement()->SetMovementMode(MOVE_Walking);
 }EndInteract();
}

bool AVarcoOperator::BuyPerk(int32 Id){int32 Price=UVarcoEconomy::PerkPrice(Id);if(bDowned||Price<0||Points<Price||Perks.Contains(Id))return false;Points-=Price;Perks.Add(Id);if(Id==11){MaxHealth=160;Health=160;}return true;}

void AVarcoOperator::StartAim(){if(!bDowned){bAiming=true;Walk();}}
void AVarcoOperator::StopAim(){bAiming=false;}
void AVarcoOperator::Tick(float DeltaSeconds){Super::Tick(DeltaSeconds);
 if(bDowned)bAiming=false;
 const float Speed=GetVelocity().Size2D();
 const float Strength=bBodycam?FMath::Clamp(BodycamStrength,0.f,1.f):0.f;
 const float Motion=FMath::Clamp(Speed/412.f,0.f,1.5f)*Strength*(bAiming?.25f:1.f);
 BobPhase+=DeltaSeconds*(Speed>10.f?9.f:2.f);
 const FVector Offset(0,FMath::Sin(BobPhase*.5f)*1.8f*Motion,64.f+FMath::Sin(BobPhase)*2.2f*Motion);
 Camera->SetRelativeLocation(FMath::VInterpTo(Camera->GetRelativeLocation(),Offset,DeltaSeconds,12.f));
 Camera->SetFieldOfView(FMath::FInterpTo(Camera->FieldOfView,bAiming?72.f:95.f,DeltaSeconds,12.f));
 UpdateFPS(DeltaSeconds);
 if(!bDowned&&Perks.Contains(17)&&GetWorld()->GetTimeSeconds()-LastDamageTime>=5.0)Health=FMath::Min(MaxHealth,Health+7.f*DeltaSeconds);}

namespace {
 int32 DepotIndex(const AVarcoOperator* P){
 for(int32 I=0;I<2;++I){auto* PC=UGameplayStatics::GetPlayerController(P->GetWorld(),I);if(PC&&PC->GetPawn()==P)return I;}
 return INDEX_NONE;
 }
 bool CanWithdraw(const AVarcoOperator* P){
 if(P->bDowned||DepotIndex(P)==INDEX_NONE)return false;
 for(TActorIterator<AVarcoWaveDirector> W(P->GetWorld());W;++W)return W->Wave<=1&&!W->bGameOver&&!W->bVictory;
 return false;
 }
 UVarcoSaveGame* LoadDepot(){return Cast<UVarcoSaveGame>(UGameplayStatics::LoadGameFromSlot(TEXT("Varco13"),0));}
}
TArray<int32> AVarcoOperator::DepotItems() const{
 int32 I=DepotIndex(this);auto* S=LoadDepot();if(!S||I==INDEX_NONE)return {};
 return I==0?S->Alfa.Items:S->Bravo.Items;
}
int32 AVarcoOperator::DepotWallet() const{
 int32 I=DepotIndex(this);auto* S=LoadDepot();if(!S||I==INDEX_NONE)return 0;
 return I==0?S->Alfa.Wallet:S->Bravo.Wallet;
}
bool AVarcoOperator::WithdrawDepotItem(int32 Index){
 if(!CanWithdraw(this)||!Inventory)return false;
 auto* S=LoadDepot();if(!S)return false;
 auto& D=DepotIndex(this)==0?S->Alfa:S->Bravo;
 if(!D.Items.IsValidIndex(Index)||!Inventory->Pickup(D.Items[Index]))return false;
 D.Items.RemoveAt(Index);
 if(!UGameplayStatics::SaveGameToSlot(S,TEXT("Varco13"),0)){Inventory->RemoveItem(Inventory->Items.Num()-1);return false;}
 return true;
}
bool AVarcoOperator::ClaimDepotWallet(){
 if(!CanWithdraw(this))return false;
 auto* S=LoadDepot();if(!S)return false;
 auto& D=DepotIndex(this)==0?S->Alfa:S->Bravo;
 const int32 Amount=D.Wallet;if(Amount<=0)return false;D.Wallet=0;
 if(!UGameplayStatics::SaveGameToSlot(S,TEXT("Varco13"),0))return false;
 Award(Amount);return true;
}

float AVarcoOperator::DamageMultiplier() const {const float M[]={1.f,2.f,3.f,4.5f};return M[FMath::Clamp(FusionLevel,0,3)]*(Perks.Contains(13)?1.32f:1.f);}
bool AVarcoOperator::UpgradeWeapon(){const int32 Cost[]={5000,15000,30000};if(bDowned||FusionLevel<0||FusionLevel>=3||Points<Cost[FusionLevel])return false;Points-=Cost[FusionLevel];++FusionLevel;return true;}

bool AVarcoOperator::BuyWallWeapon(int32 Id,int32 Price){
 if(bDowned||Id<0||Id>6||Price<=0)return false;
 const int32 Mag=UVarcoEconomy::Weapon(Id).Magazine;
 if(GunId==Id||OtherGun==Id){const bool Active=GunId==Id;int32& Stock=Active?Reserve:OtherReserve;const int32 Level=Active?FusionLevel:OtherFusionLevel;const int32 Cost=Level>0?4500:Price/2;if(Points<Cost||Stock>=Mag*4)return false;Points-=Cost;Stock=Mag*4;return true;}
 if(Points<Price||!EquipWeapon(Id))return false;Points-=Price;return true;
}

void AVarcoOperator::BeginPlay(){
 Super::BeginPlay();
 if(auto* Arms=LoadObject<USkeletalMesh>(nullptr,TEXT("/Game/VarcoAssets/Arms/SK_Arms.SK_Arms")))FPSArms->SetSkeletalMesh(Arms);
 const TCHAR* Names[]={TEXT("Idle"),TEXT("AimPose"),TEXT("run"),TEXT("Reload"),TEXT("IdleFire"),TEXT("AimFire")};
 for(const TCHAR* Name:Names){const FString Path=FString::Printf(TEXT("/Game/VarcoAssets/Arms/%s.%s"),Name,Name);FPSAnimations.Add(LoadObject<UAnimSequence>(nullptr,*Path));}
 if(!FPSArms->GetSkeletalMeshAsset() || !FPSAnimations[0]){
 if(auto* Demo=LoadObject<USkeletalMesh>(nullptr,TEXT("/Game/CT_Components/Demos/EpicContents/FirstPersonPack/FirstPersonArms/Character/Mesh/SK_Mannequin_Arms.SK_Mannequin_Arms"))){
 bDemoArms=true;FPSArms->SetSkeletalMesh(Demo);FPSAnimations.Reset();
 const TCHAR* DemoNames[]={TEXT("FP_Rifle_Idle"),TEXT("FP_Rifle_Idle"),TEXT("FP_Rifle_Run"),TEXT("FP_Rifle_Idle"),TEXT("FP_Rifle_Fire"),TEXT("FP_Rifle_Fire")};
 for(const TCHAR* Name:DemoNames){const FString Path=FString::Printf(TEXT("/Game/CT_Components/Demos/EpicContents/FirstPersonPack/FirstPersonArms/Animations/%s.%s"),Name,Name);FPSAnimations.Add(LoadObject<UAnimSequence>(nullptr,*Path));}
 }}
 FPSDemoWeapon->SetSkeletalMesh(LoadObject<USkeletalMesh>(nullptr,TEXT("/Game/CT_Components/Demos/EpicContents/FirstPersonPack/FPWeapon/Mesh/SK_FPGun.SK_FPGun")));
 UE_LOG(LogTemp,Warning,TEXT("VARCO FPS PATCH 05: Arms=%s DemoWeapon=%s"),*GetNameSafe(FPSArms->GetSkeletalMeshAsset()),*GetNameSafe(FPSDemoWeapon->GetSkeletalMeshAsset()));
 AKVisual=LoadObject<UStaticMesh>(nullptr,TEXT("/Game/VarcoAssets/Weapons/SM_AK47.SM_AK47"));
 PistolVisual=LoadObject<UStaticMesh>(nullptr,TEXT("/Game/VarcoAssets/Weapons/SM_DesertEagle.SM_DesertEagle"));
 RifleShot=LoadObject<USoundBase>(nullptr,TEXT("/Game/VarcoAssets/Audio/AK47Shot.AK47Shot"));
 PistolShot=LoadObject<USoundBase>(nullptr,TEXT("/Game/VarcoAssets/Audio/PistolShot.PistolShot"));
 if(!RifleShot)RifleShot=LoadObject<USoundBase>(nullptr,TEXT("/Game/CT_Components/Demos/EpicContents/FirstPersonPack/FPWeapon/Audio/FirstPersonTemplateWeaponFire02.FirstPersonTemplateWeaponFire02"));
 if(!PistolShot)PistolShot=RifleShot;
 auto* Cube=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube"));
 FPSWeapon->SetStaticMesh(Cube);FPSGrip->SetStaticMesh(Cube);
 FPSWeapon->SetRelativeScale3D(FVector(.20,.045,.055));
 FPSGrip->SetRelativeLocation(FVector(-.25,0,-.8));FPSGrip->SetRelativeScale3D(FVector(.28,.85,1.7));FPSGrip->SetRelativeRotation(FRotator(0,0,0));
}
void AVarcoOperator::UpdateFPS(float Dt){
 auto* WeaponAsset=GunId==3?AKVisual.Get():(GunId==6?PistolVisual.Get():nullptr);
 const bool bUseDemo=!WeaponAsset && FPSDemoWeapon->GetSkeletalMeshAsset()!=nullptr;
 if(WeaponAsset){FPSWeapon->SetStaticMesh(WeaponAsset);FPSWeapon->SetRelativeScale3D(FVector(1));FPSGrip->SetVisibility(false);}
 else {static UStaticMesh* Cube=LoadObject<UStaticMesh>(nullptr,TEXT("/Engine/BasicShapes/Cube.Cube"));FPSWeapon->SetStaticMesh(Cube);FPSWeapon->SetRelativeScale3D(FVector(.20,.045,.055));FPSGrip->SetVisibility(!bDowned);}
 MuzzleLight->SetVisibility(!bDowned&&GetWorld()->GetTimeSeconds()<FireVisualUntil-.10);
 const bool Reloading=GetWorldTimerManager().IsTimerActive(ReloadTimer);
 const bool Shooting=GetWorld()->GetTimeSeconds()<FireVisualUntil;
 const bool Running=GetVelocity().Size2D()>450.f;
 const int32 State=Reloading?3:(Shooting?(bAiming?5:4):(bAiming?1:(Running?2:0)));
 if(State!=FPSState){
 FPSState=State;
 if(FPSAnimations.IsValidIndex(State)&&FPSAnimations[State])FPSArms->PlayAnimation(FPSAnimations[State].Get(),State<3);
 }
 VisualKick=FMath::FInterpTo(VisualKick,0.f,Dt,15.f);
 // The imported arms retain a full-body skeleton. Anchor the visible grip
 // in camera space instead of treating the skeleton root as the grip.
 const FVector GripTarget=(bAiming?FVector(43,0,-12):FVector(43,12,-20))+FVector(-VisualKick*3,0,Running?-6.f:0.f);
 FPSArms->SetRelativeRotation(FRotator(0,-90,0));
 const FName Hand=FPSArms->GetBoneIndex(TEXT("hand_r"))!=INDEX_NONE?FName(TEXT("hand_r")):FName(TEXT("ik_hand_gun"));
 FVector Grip=GripTarget;
 if(FPSArms->GetBoneIndex(Hand)!=INDEX_NONE){
 const FVector CurrentGrip=Camera->GetComponentTransform().InverseTransformPosition(FPSArms->GetSocketLocation(Hand));
 const FVector Corrected=FPSArms->GetRelativeLocation()+GripTarget-CurrentGrip;
 FPSArms->SetRelativeLocation(FMath::VInterpTo(FPSArms->GetRelativeLocation(),Corrected,Dt,20.f));
 Grip=Camera->GetComponentTransform().InverseTransformPosition(FPSArms->GetSocketLocation(Hand));
 }else{
 FPSArms->SetRelativeLocation(FVector(0,0,-150));
 }
 FPSWeapon->SetRelativeLocation(Grip+FVector(8,0,3));
 FPSWeapon->SetRelativeRotation(FRotator(VisualKick*4.f,0,0));
 FPSDemoWeapon->SetRelativeLocation(Grip+FVector(0,0,3));
 FPSDemoWeapon->SetRelativeRotation(FRotator(VisualKick*4.f,-90,0));
 FPSDemoWeapon->SetRelativeScale3D(FVector(.65f));
 FPSDemoWeapon->SetVisibility(!bDowned&&bUseDemo);
 FPSArms->SetVisibility(!bDowned);FPSWeapon->SetVisibility(!bDowned&&!bUseDemo);FPSGrip->SetVisibility(!bDowned&&!bUseDemo&&!WeaponAsset);
}

void AVarcoOperator::ShotEffects(const FVector& End){
 const FVector Muzzle=Camera->GetComponentLocation()+Camera->GetForwardVector()*65.f+Camera->GetRightVector()*(bAiming?0.f:10.f)-Camera->GetUpVector()*8.f;
 DrawDebugLine(GetWorld(),Muzzle,End,FColor(255,195,85),false,.045f,0,.65f);
 if(auto* Shot=GunId==6?PistolShot.Get():RifleShot.Get())UGameplayStatics::PlaySoundAtLocation(this,Shot,Muzzle);
}
