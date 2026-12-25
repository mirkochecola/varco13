#include "VarcoChaser.h"
#include "Components/SkeletalMeshComponent.h"
#include "Engine/SkeletalMesh.h"
#include "Animation/AnimSequence.h"
#include "Sound/SoundBase.h"
#include "VarcoOperator.h"
#include "NavigationSystem.h"
#include "NavigationPath.h"
#include "GameFramework/PlayerController.h"
#include "Engine/World.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Components/CapsuleComponent.h"
#include "Components/StaticMeshComponent.h"
#include "UObject/ConstructorHelpers.h"
#include "Engine/StaticMesh.h"
#include "Kismet/GameplayStatics.h"
AVarcoChaser::AVarcoChaser(){
 PrimaryActorTick.bCanEverTick=true;
 GetCharacterMovement()->bRunPhysicsWithNoController=true;
 GetCharacterMovement()->bOrientRotationToMovement=true;
 bUseControllerRotationYaw=false;
 auto* Body=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("PlaceholderBody"));
 Placeholder=Body;
 Body->SetupAttachment(GetCapsuleComponent());
 static ConstructorHelpers::FObjectFinder<UStaticMesh> BodyMeshAsset(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
 if(BodyMeshAsset.Succeeded())Body->SetStaticMesh(BodyMeshAsset.Object);
 Body->SetRelativeScale3D(FVector(.55,.55,1.65));
 Body->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}
void AVarcoChaser::BeginPlay(){
 Super::BeginPlay();
 auto* Visual=LoadObject<USkeletalMesh>(nullptr,TEXT("/Game/VarcoAssets/Zombie/SK_Zombie.SK_Zombie"));
 if(Visual){
 GetMesh()->SetSkeletalMesh(Visual);
 GetMesh()->SetRelativeLocation(FVector(0,0,-GetCapsuleComponent()->GetScaledCapsuleHalfHeight()));
 GetMesh()->SetRelativeRotation(FRotator(0,-90,0));
 GetMesh()->SetCollisionEnabled(ECollisionEnabled::NoCollision);
 Placeholder->SetVisibility(false);
 auto LoadAnim=[](const TCHAR* Path){return LoadObject<UAnimSequence>(nullptr,Path);};
 WalkAnim=LoadAnim(TEXT("/Game/VarcoAssets/Zombie/A_Walk.A_Walk"));
 RunAnim=LoadAnim(TEXT("/Game/VarcoAssets/Zombie/A_Run.A_Run"));
 AttackAnim=LoadAnim(TEXT("/Game/VarcoAssets/Zombie/A_Attack.A_Attack"));
 IdleAnim=LoadAnim(TEXT("/Game/VarcoAssets/Zombie/A_Idle.A_Idle"));
 }
 for(int32 I=1;I<=4;++I){
 FString Path=FString::Printf(TEXT("/Game/VarcoAssets/Audio/attack%d.attack%d"),I,I);
 if(auto* S=LoadObject<USoundBase>(nullptr,*Path))AttackSounds.Add(S);
 }
}
void AVarcoChaser::UpdateVisual(){
 if(!GetMesh()->GetSkeletalMeshAsset())return;
 const float Speed=GetVelocity().Size2D();
 UAnimSequence* Desired=AttackCooldown>1.f?AttackAnim.Get():(Speed>180.f?RunAnim.Get():(Speed>10.f?WalkAnim.Get():IdleAnim.Get()));
 if(Desired&&Desired!=CurrentAnim.Get()){CurrentAnim=Desired;GetMesh()->PlayAnimation(Desired,Desired!=AttackAnim.Get());}
}
void AVarcoChaser::Tick(float Dt){
 Super::Tick(Dt); if(bDead)return;
 AttackCooldown=FMath::Max(0.f,AttackCooldown-Dt);
 UpdateVisual();
 RetargetClock-=Dt;
 auto* Target=CachedTarget.Get();
 if(RetargetClock<=0 || !Target || Target->bDowned){
 RetargetClock=.25f;Target=nullptr;float Best=MAX_flt;
 for(auto It=GetWorld()->GetPlayerControllerIterator();It;++It){
 auto* PC=It->Get();auto* P=PC?Cast<AVarcoOperator>(PC->GetPawn()):nullptr;
 if(!P||P->bDowned)continue;
 float D=FVector::DistSquared(P->GetActorLocation(),GetActorLocation());
 if(D<Best){Best=D;Target=P;}
 }
 CachedTarget=Target;}
 if(!Target)return;
 FVector Delta=Target->GetActorLocation()-GetActorLocation(); Delta.Z=0;
 if(Delta.SizeSquared()>FMath::Square(140.f)){
 PathClock-=Dt;
 if(PathClock<=0){
 PathClock=.65f+FMath::FRandRange(0.f,.2f);Route.Reset();RouteIndex=0;
 if(auto* Path=UNavigationSystemV1::FindPathToLocationSynchronously(this,GetActorLocation(),Target->GetActorLocation(),this)){
 if(Path->IsValid()&&!Path->IsPartial()){Route=Path->PathPoints;RouteIndex=1;}
 }
 }
 while(Route.IsValidIndex(RouteIndex)&&FVector::DistSquared2D(GetActorLocation(),Route[RouteIndex])<FMath::Square(65.f))++RouteIndex;
 if(Route.IsValidIndex(RouteIndex)){Delta=Route[RouteIndex]-GetActorLocation();Delta.Z=0;}
 AddMovementInput(Delta.GetSafeNormal(),1.f,true);return;
 }
 if(AttackCooldown>0)return;
 FHitResult Hit; FCollisionQueryParams Params;Params.AddIgnoredActor(this);
 if(GetWorld()->LineTraceSingleByChannel(Hit,GetActorLocation(),Target->GetActorLocation(),ECC_Visibility,Params) && Hit.GetActor()!=Target)return;
 UGameplayStatics::ApplyDamage(Target,bBoss?43.f:12.f,nullptr,this,UDamageType::StaticClass());
 AttackCooldown=1.41f;
 if(AttackSounds.Num()>0)UGameplayStatics::PlaySoundAtLocation(this,AttackSounds[FMath::RandRange(0,AttackSounds.Num()-1)].Get(),GetActorLocation());
}