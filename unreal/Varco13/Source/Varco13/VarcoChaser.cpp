#include "VarcoChaser.h"
#include "VarcoOperator.h"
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
 Body->SetupAttachment(GetCapsuleComponent());
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Mesh(TEXT("/Engine/BasicShapes/Cylinder.Cylinder"));
 if(Mesh.Succeeded())Body->SetStaticMesh(Mesh.Object);
 Body->SetRelativeScale3D(FVector(.55,.55,1.65));
 Body->SetCollisionEnabled(ECollisionEnabled::NoCollision);
}
void AVarcoChaser::Tick(float Dt){
 Super::Tick(Dt); if(bDead)return;
 AttackCooldown=FMath::Max(0.f,AttackCooldown-Dt);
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
 if(Delta.SizeSquared()>FMath::Square(140.f)){AddMovementInput(Delta.GetSafeNormal(),1.f,true);return;}
 if(AttackCooldown>0)return;
 FHitResult Hit; FCollisionQueryParams Params;Params.AddIgnoredActor(this);
 if(GetWorld()->LineTraceSingleByChannel(Hit,GetActorLocation(),Target->GetActorLocation(),ECC_Visibility,Params) && Hit.GetActor()!=Target)return;
 UGameplayStatics::ApplyDamage(Target,bBoss?43.f:12.f,nullptr,this,UDamageType::StaticClass());
 AttackCooldown=1.41f;
}