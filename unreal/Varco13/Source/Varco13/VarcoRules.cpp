#include "VarcoRules.h"
int32 UVarcoRules::WaveEnemyCount(int32 Wave, bool bCoop) {
 Wave=FMath::Clamp(Wave,1,100000);
 return 4+2*Wave+(bCoop?3+Wave:0);
}
int32 UVarcoRules::WaveBossCount(int32 Wave) {
 return Wave>0 && Wave%5==0 ? Wave/5 : 0;
}
float UVarcoRules::SpawnInterval(int32 Wave) {
 return FMath::Max(0.46f,1.49f-Wave*0.087f);
}
int32 UVarcoRules::KillPoints(bool bBoss,bool bHeadshot) {
 return bBoss?500:(bHeadshot?150:100);
}
int32 UVarcoRules::LootLimit(int32 Wave) {
 return FMath::Clamp(1+Wave/6,1,3);
}