#include "VarcoOperator.h"
#include "VarcoInventory.h"
#include "VarcoGate.h"
#include "VarcoInfected.h"
#include "Camera/CameraComponent.h"
#include "Components/SpotLightComponent.h"
#include "Components/InputComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Engine/World.h"
#include "TimerManager.h"
#include "Kismet/GameplayStatics.h"
AVarcoOperator::AVarcoOperator(){
 Inventory=CreateDefaultSubobject<UVarcoInventory>(TEXT("Inventory"));
 Camera=CreateDefaultSubobject<UCameraComponent>(TEXT("Camera"));
 Camera->SetupAttachment(GetRootComponent()); Camera->SetRelativeLocation(FVector(0,0,64)); Camera->bUsePawnControlRotation=true;
 Torch=CreateDefaultSubobject<USpotLightComponent>(TEXT("Torch")); Torch->SetupAttachment(Camera); Torch->SetVisibility(false); Torch->SetIntensity(2500); Torch->SetAttenuationRadius(1800);
 GetCharacterMovement()->MaxWalkSpeed=412;
}
void AVarcoOperator::SetupPlayerInputComponent(UInputComponent* I){
 Super::SetupPlayerInputComponent(I);
 I->BindAxis("Forward",this,&AVarcoOperator::Forward); I->BindAxis("Right",this,&AVarcoOperator::Right);
 I->BindAxis("Turn",this,&AVarcoOperator::Turn); I->BindAxis("Look",this,&AVarcoOperator::Look);
 I->BindAction("Interact",IE_Pressed,this,&AVarcoOperator::Interact);
 I->BindAction("Fire",IE_Pressed,this,&AVarcoOperator::Fire); I->BindAction("Reload",IE_Pressed,this,&AVarcoOperator::Reload);
 I->BindAction("Torch",IE_Pressed,this,&AVarcoOperator::ToggleTorch);
 I->BindAction("Jump",IE_Pressed,this,&ACharacter::Jump); I->BindAction("Jump",IE_Released,this,&ACharacter::StopJumping);
 I->BindAction("Sprint",IE_Pressed,this,&AVarcoOperator::Sprint); I->BindAction("Sprint",IE_Released,this,&AVarcoOperator::Walk);
}
void AVarcoOperator::Forward(float V){if(!bDowned) AddMovementInput(GetActorForwardVector(),V);}
void AVarcoOperator::Right(float V){if(!bDowned) AddMovementInput(GetActorRightVector(),V);}
void AVarcoOperator::Turn(float V){AddControllerYawInput(V);}
void AVarcoOperator::Look(float V){AddControllerPitchInput(V);}
void AVarcoOperator::Sprint(){GetCharacterMovement()->MaxWalkSpeed=642;}
void AVarcoOperator::Walk(){GetCharacterMovement()->MaxWalkSpeed=412;}
void AVarcoOperator::ToggleTorch(){Torch->ToggleVisibility();}
void AVarcoOperator::Fire(){
 if(bDowned || GetWorldTimerManager().IsTimerActive(ReloadTimer) || GetWorld()->GetTimeSeconds()<NextShot)return;
 if(Ammo<=0){Reload();return;}
 --Ammo; NextShot=GetWorld()->GetTimeSeconds()+0.205;
 FHitResult Hit; FCollisionQueryParams Params; Params.AddIgnoredActor(this);
 const FVector Start=Camera->GetComponentLocation();
 if(GetWorld()->LineTraceSingleByChannel(Hit,Start,Start+Camera->GetForwardVector()*6400,ECC_Visibility,Params)){
 if(AVarcoInfected* Enemy=Cast<AVarcoInfected>(Hit.GetActor())) Enemy->ReceiveShot(this,55.f,false);
 }
}
void AVarcoOperator::Reload(){if(!bDowned && Ammo<8 && Reserve>0 && !GetWorldTimerManager().IsTimerActive(ReloadTimer))GetWorldTimerManager().SetTimer(ReloadTimer,this,&AVarcoOperator::FinishReload,1.38f,false);}
void AVarcoOperator::FinishReload(){if(bDowned)return; int32 N=FMath::Min(8-Ammo,Reserve); Ammo+=N; Reserve-=N;}
void AVarcoOperator::Award(int32 Value){Points+=Value;}
float AVarcoOperator::TakeDamage(float Damage, FDamageEvent const& Event,AController* Instigator,AActor* Causer){
 if(bDowned)return 0; float Incoming=FMath::Max(0.f,Damage); float Absorbed=FMath::Min(Shield,Incoming); Shield-=Absorbed; float Applied=FMath::Clamp(Incoming-Absorbed,0.f,Health); Health-=Applied; if(Health<=0){bDowned=true;GetCharacterMovement()->DisableMovement();}return Applied;
}
void AVarcoOperator::Interact(){
 if(bDowned)return; FHitResult Hit; FCollisionQueryParams Params;Params.AddIgnoredActor(this);
 FVector Start=Camera->GetComponentLocation();
 if(GetWorld()->LineTraceSingleByChannel(Hit,Start,Start+Camera->GetForwardVector()*250,ECC_Visibility,Params))
 if(auto* Gate=Cast<AVarcoGate>(Hit.GetActor()))Gate->Purchase(this);
}
bool AVarcoOperator::UseItem(int32 Index){
 if(bDowned||!Inventory||!Inventory->Items.IsValidIndex(Index))return false;
 switch(Inventory->Items[Index].Id){
 case 0: if(Health>=100)return false;Health=FMath::Min(100.f,Health+35);break;
 case 1: Health=FMath::Min(100.f,Health+20);break;
 case 2: Food=FMath::Min(100.f,Food+50);break;
 case 3: Reserve+=40;break;
 case 4: Infection=FMath::Max(0.f,Infection-60);break;
 case 5: Shield=55;break;
 case 8: if(Health>=100)return false;Health=FMath::Min(100.f,Health+90);break;
 default:return false;
 }return Inventory->RemoveItem(Index);
}
