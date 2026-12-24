#include "VarcoMission.h"
#include "VarcoChaser.h"
#include "VarcoWaveDirector.h"
#include "VarcoSaveGame.h"
#include "Kismet/GameplayStatics.h"
#include "VarcoOperator.h"
#include "VarcoInventory.h"
#include "GameFramework/PlayerController.h"
#include "EngineUtils.h"
#include "Engine/World.h"
AVarcoMission::AVarcoMission(){PrimaryActorTick.bCanEverTick=true;PrimaryActorTick.TickInterval=.2f;}
void AVarcoMission::Initialize(){
 bKeeperSpawned=false;bUploadStarted=false;bEvacStarted=false;Objective=EVarcoObjective::Radio;HoldProgress=0;ReceiverIndex=0;ReceiverOrder={7,8,9};
 for(int32 I=ReceiverOrder.Num()-1;I>0;--I)ReceiverOrder.Swap(I,FMath::RandRange(0,I));
}
bool AVarcoMission::Advance(EVarcoObjective Expected){
 if(Objective!=Expected || Expected==EVarcoObjective::Complete || Expected==EVarcoObjective::Receivers || Expected==EVarcoObjective::Upload || Expected==EVarcoObjective::Evacuation)return false;
 Objective=static_cast<EVarcoObjective>(static_cast<uint8>(Objective)+1);HoldProgress=0;return true;
}
bool AVarcoMission::Tune(int32 Receiver){
 if(Objective!=EVarcoObjective::Receivers || !ReceiverOrder.IsValidIndex(ReceiverIndex))return false;
 if(ReceiverOrder[ReceiverIndex]!=Receiver){ReceiverIndex=0;return false;}
 if(++ReceiverIndex==ReceiverOrder.Num())Objective=EVarcoObjective::Keeper;
 return true;
}
bool AVarcoMission::UpdateHold(float Seconds,bool bTeamPresent,int32 CompletedWaves){
 if(!bTeamPresent || !FMath::IsFinite(Seconds) || Seconds<=0)return false;
 bool bUpload=Objective==EVarcoObjective::Upload;
 if(!bUpload && (Objective!=EVarcoObjective::Evacuation || CompletedWaves<5))return false;
 HoldProgress+=Seconds;
 if(HoldProgress<(bUpload?30.f:20.f))return false;
 Objective=bUpload?EVarcoObjective::Pumps:EVarcoObjective::Complete;HoldProgress=0;return true;
}
void AVarcoMission::Tick(float DeltaSeconds){
 Super::Tick(DeltaSeconds);
 if(Objective==EVarcoObjective::Keeper&&!bKeeperSpawned){
 auto* E=GetWorld()->SpawnActor<AVarcoChaser>(KeeperSpawn,FRotator::ZeroRotator);
 if(E){E->Configure(5,2,true);E->bMissionKeeper=true;bKeeperSpawned=true;}
 }
 if((Objective==EVarcoObjective::Upload&&bUploadStarted)||(Objective==EVarcoObjective::Evacuation&&bEvacStarted)){
 const bool bEvac=Objective==EVarcoObjective::Evacuation;
 const FVector Center=bEvac?EvacLocation:UploadLocation;
 int32 Completed=0;AVarcoWaveDirector* Director=nullptr;
 for(TActorIterator<AVarcoWaveDirector> W(GetWorld());W;++W){Director=*W;Completed=FMath::Max(0,W->Wave-(W->bIntermission?0:1));break;}
 bool Any=false,All=true;
 for(TActorIterator<AVarcoOperator> It(GetWorld());It;++It){Any=true;All&=!It->bDowned&&FVector::DistSquared(It->GetActorLocation(),Center)<=FMath::Square(500.f);}
 if(UpdateHold(DeltaSeconds,Any&&All,Completed)&&bEvac){
 auto* Save=Cast<UVarcoSaveGame>(UGameplayStatics::LoadGameFromSlot(TEXT("Varco13"),0));
 if(!Save)Save=Cast<UVarcoSaveGame>(UGameplayStatics::CreateSaveGameObject(UVarcoSaveGame::StaticClass()));
 if(Save){
 Save->BestWave=FMath::Max(Save->BestWave,Completed);
 ++Save->SuccessfulExtractions;
 for(int32 I=0;I<2;++I){
 auto* PC=UGameplayStatics::GetPlayerController(GetWorld(),I);
 auto* P=PC?Cast<AVarcoOperator>(PC->GetPawn()):nullptr;
 if(!P||!P->Inventory)continue;
 FVarcoDepot& Depot=I==0?Save->Alfa:Save->Bravo;
 TArray<FVarcoItem> Extracted=P->Inventory->Items;Extracted.Append(P->Inventory->Pockets);
 for(const auto& Item:Extracted){
 if(Item.Id==7)Depot.Wallet+=250;
 else if(Item.Id>=0&&Item.Id<=8&&Depot.Items.Num()<96)Depot.Items.Add(Item.Id);
 }
 }
 UGameplayStatics::SaveGameToSlot(Save,TEXT("Varco13"),0);
 }
 if(Director)Director->FinishVictory();
 }
 }
}
