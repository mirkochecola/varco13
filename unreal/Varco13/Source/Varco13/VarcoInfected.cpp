#include "VarcoInfected.h"
#include "VarcoOperator.h"
#include "VarcoRules.h"
#include "VarcoMission.h"
#include "VarcoPowerup.h"
#include "EngineUtils.h"
#include "Engine/World.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
AVarcoInfected::AVarcoInfected(){GetCapsuleComponent()->SetCollisionResponseToChannel(ECC_Visibility,ECR_Block);}
void AVarcoInfected::Configure(int32 Wave,int32 Variant,bool Boss){
 const float HP[]={1.f,.84f,1.86f}; const float Speed[]={1.f,1.62f,.79f};
 Variant=FMath::Clamp(Variant,0,2); Wave=FMath::Max(1,Wave); bBoss=Boss;
 const float W=static_cast<float>(Wave);
 const float Late=FMath::Max(0.f,W-10.f);
 const float BaseHealth=180.f+40.f*(W-1.f)+2.f*Late*Late+10.f*Late;
 Health=Boss?FMath::Max(1260.f+W*104.f,BaseHealth*4.f):BaseHealth*HP[Variant];
 GetCharacterMovement()->MaxWalkSpeed=Boss?243.f:(134.f+Wave*14.f)*Speed[Variant];
}
void AVarcoInfected::ReceiveShot(AVarcoOperator* Shooter,float Damage,bool bHeadshot){
 if(bDead)return; if(Shooter&&Shooter->HasInstaKill()&&!bBoss)Damage=FMath::Max(Damage,Health); Health-=FMath::Max(0.f,Damage)*(bHeadshot?3.f:1.f);
 if(Health<=0){bDead=true; if(Shooter)Shooter->Award(UVarcoRules::KillPoints(bBoss,bHeadshot)); if(!bBoss&&FMath::FRand()<.035f){auto* Drop=GetWorld()->SpawnActor<AVarcoPowerup>(GetActorLocation(),FRotator::ZeroRotator);if(Drop)Drop->Kind=FMath::RandRange(0,3);} if(bMissionKeeper)for(TActorIterator<AVarcoMission> It(GetWorld());It;++It){It->Advance(EVarcoObjective::Keeper);break;} Destroy();}
}