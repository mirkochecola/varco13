#include "VarcoInfected.h"
#include "VarcoOperator.h"
#include "VarcoRules.h"
#include "VarcoMission.h"
#include "EngineUtils.h"
#include "Engine/World.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
AVarcoInfected::AVarcoInfected(){GetCapsuleComponent()->SetCollisionResponseToChannel(ECC_Visibility,ECR_Block);}
void AVarcoInfected::Configure(int32 Wave,int32 Variant,bool Boss){
 const float HP[]={1.f,.84f,1.86f}; const float Speed[]={1.f,1.62f,.79f};
 Variant=FMath::Clamp(Variant,0,2); Wave=FMath::Max(1,Wave); bBoss=Boss;
 Health=Boss?1260.f+Wave*104.f:(76.f+Wave*9.f)*HP[Variant];
 GetCharacterMovement()->MaxWalkSpeed=Boss?243.f:(134.f+Wave*14.f)*Speed[Variant];
}
void AVarcoInfected::ReceiveShot(AVarcoOperator* Shooter,float Damage,bool bHeadshot){
 if(bDead)return; Health-=FMath::Max(0.f,Damage)*(bHeadshot?3.f:1.f);
 if(Health<=0){bDead=true; if(Shooter)Shooter->Award(UVarcoRules::KillPoints(bBoss,bHeadshot)); if(bMissionKeeper)for(TActorIterator<AVarcoMission> It(GetWorld());It;++It){It->Advance(EVarcoObjective::Keeper);break;} Destroy();}
}