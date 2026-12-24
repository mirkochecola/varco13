#include "VarcoMission.h"
AVarcoMission::AVarcoMission(){PrimaryActorTick.bCanEverTick=false;}
void AVarcoMission::Initialize(){
 Objective=EVarcoObjective::Radio;HoldProgress=0;ReceiverIndex=0;ReceiverOrder={7,8,9};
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
 if(HoldProgress<(bUpload?18.f:20.f))return false;
 Objective=bUpload?EVarcoObjective::Pumps:EVarcoObjective::Complete;HoldProgress=0;return true;
}