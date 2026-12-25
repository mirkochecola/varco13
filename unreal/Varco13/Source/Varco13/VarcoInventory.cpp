#include "VarcoInventory.h"
bool UVarcoInventory::Fits(FIntPoint P,FIntPoint S,int32 Ignore)const{
 if(P.X<0||P.Y<0||S.X<1||S.Y<1||P.X>6-S.X||P.Y>4-S.Y)return false;
 for(int32 I=0;I<Items.Num();++I){
 if(I==Ignore)continue;const auto& O=Items[I];
 if(P.X<O.Position.X+O.Size.X && P.X+S.X>O.Position.X && P.Y<O.Position.Y+O.Size.Y && P.Y+S.Y>O.Position.Y)return false;
 }return true;
}
bool UVarcoInventory::Pickup(int32 Id){
 const FIntPoint Sizes[]={ {1,1},{1,2},{2,1},{2,1},{1,1},{2,2},{1,1},{2,2},{2,2} };
 if(Id<0||Id>=9)return false;
 for(int32 R=0;R<2;++R){FIntPoint S=R?FIntPoint(Sizes[Id].Y,Sizes[Id].X):Sizes[Id];
 for(int32 Y=0;Y<4;++Y)for(int32 X=0;X<6;++X)if(Fits(FIntPoint(X,Y),S)){
 FVarcoItem Item;Item.Id=Id;Item.Position=FIntPoint(X,Y);Item.Size=S;Items.Add(Item);return true;
 }}return false;
}
bool UVarcoInventory::MoveItem(int32 Index,FIntPoint P,bool Rotate){
 if(!Items.IsValidIndex(Index))return false;
 auto& Item=Items[Index];FIntPoint S=Rotate?FIntPoint(Item.Size.Y,Item.Size.X):Item.Size;
 if(!Fits(P,S,Index))return false;Item.Position=P;Item.Size=S;return true;
}
bool UVarcoInventory::RemoveItem(int32 Index){if(!Items.IsValidIndex(Index))return false;Items.RemoveAt(Index);return true;}

bool UVarcoInventory::TransferPocket(int32 Index,bool bToPocket){
 if(bToPocket){if(!Items.IsValidIndex(Index)||Pockets.Num()>=4||Items[Index].Size!=FIntPoint(1,1))return false;auto Item=Items[Index];Item.Position=FIntPoint(Pockets.Num(),0);Pockets.Add(Item);Items.RemoveAt(Index);return true;}
 if(!Pockets.IsValidIndex(Index)||!Pickup(Pockets[Index].Id))return false;Pockets.RemoveAt(Index);for(int32 I=0;I<Pockets.Num();++I)Pockets[I].Position=FIntPoint(I,0);return true;
}
float UVarcoInventory::CarriedWeight()const{
 const float Kg[]={.15f,.2f,.45f,.6f,.12f,2.4f,.1f,.3f,1.1f};float Total=0;
 for(const auto& I:Items)if(I.Id>=0&&I.Id<9)Total+=Kg[I.Id];
 for(const auto& I:Pockets)if(I.Id>=0&&I.Id<9)Total+=Kg[I.Id];return Total;
}
