#include "VarcoWaveDirector.h"
#include "VarcoInfected.h"
#include "VarcoRules.h"
#include "VarcoOperator.h"
#include "EngineUtils.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "Engine/World.h"
#include "TimerManager.h"
void AVarcoWaveDirector::StartWaves(){if(Wave==0 && SpawnPoints.Num()>0)BeginWave();}
void AVarcoWaveDirector::BeginWave(){
 bIntermission=false; ++Wave; Remaining=UVarcoRules::WaveEnemyCount(Wave,bCoop); BossRemaining=UVarcoRules::WaveBossCount(Wave);
 GetWorldTimerManager().SetTimer(Timer,this,&AVarcoWaveDirector::Step,UVarcoRules::SpawnInterval(Wave),true,.8f);
}
void AVarcoWaveDirector::Step(){
 bool AnyPlayer=false,AnyStanding=false;
 for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It){AnyPlayer=true;AnyStanding|=!It->bDowned;}
 if(AnyPlayer&&!AnyStanding){bGameOver=true;GetWorldTimerManager().ClearTimer(Timer);return;}
 Active.RemoveAll([](const TWeakObjectPtr<AVarcoInfected>& E){return !E.IsValid() || E->bDead;});
 AliveEnemies=Active.Num();
 if(Remaining==0 && BossRemaining==0 && Active.IsEmpty()){
 bIntermission=true;
 for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It){auto* P=*It;if(P->bDowned){P->bDowned=false;P->Health=50;P->GetCharacterMovement()->SetMovementMode(MOVE_Walking);}else P->Health=FMath::Min(P->MaxHealth,P->Health+15.f);P->Reserve+=P->GunId==6?6:12;}
 GetWorldTimerManager().ClearTimer(Timer);
 GetWorldTimerManager().SetTimer(Timer,this,&AVarcoWaveDirector::BeginWave,Wave>=5?22.f:11.f,false);return;
 }
 if(Active.Num()>=12 || SpawnPoints.IsEmpty() || (Remaining==0 && BossRemaining==0))return;
 AActor* Point=SpawnPoints[FMath::RandRange(0,SpawnPoints.Num()-1)]; if(!IsValid(Point))return;
 UClass* Class=EnemyClass?EnemyClass.Get():AVarcoInfected::StaticClass();
 auto* Enemy=GetWorld()->SpawnActor<AVarcoInfected>(Class,Point->GetActorLocation(),Point->GetActorRotation());
 if(!Enemy)return;
 bool Boss=BossRemaining>0;
 int32 Variant=Boss?2:((Wave>2 && FMath::FRand()<.21f)?2:((Wave>=2 && FMath::FRand()<.34f)?1:0));
 Enemy->Configure(Wave,Variant,Boss);Active.Add(Enemy);
 if(Boss)--BossRemaining;else --Remaining;
}
void AVarcoWaveDirector::FinishVictory(){
 bVictory=true;GetWorldTimerManager().ClearTimer(Timer);
 for(auto& E:Active)if(E.IsValid())E->Destroy();
 Active.Empty();AliveEnemies=0;Remaining=0;
}
