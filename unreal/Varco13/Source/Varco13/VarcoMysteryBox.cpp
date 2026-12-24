#include "VarcoMysteryBox.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AVarcoMysteryBox::AVarcoMysteryBox(){
 Mesh=CreateDefaultSubobject<UStaticMeshComponent>(TEXT("Box"));SetRootComponent(Mesh);
 static ConstructorHelpers::FObjectFinder<UStaticMesh> Cube(TEXT("/Engine/BasicShapes/Cube.Cube"));
 if(Cube.Succeeded())Mesh->SetStaticMesh(Cube.Object);
 Mesh->SetRelativeScale3D(FVector(1.6,.8,.8));Mesh->SetCollisionProfileName(TEXT("BlockAll"));
}