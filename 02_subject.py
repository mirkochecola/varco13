"""VARCO 13. Clothed human-scale skinned characters generated from MPFB head and hand polygons.
Run blender -b --factory-startup --python studio/02_subject.py -- 2 9 ..."""
from pathlib import Path
import bpy,math,random,sys,numpy as np
from mathutils import Vector,Matrix,Euler
from math import sin,cos,pi
src=Path(__file__).parent
stage=src.parent/'prove'/'npc'
stage.mkdir(parents=True,exist_ok=True)
old=(src/'base.py').read_text(encoding="utf-8-sig")
old=old.replace('s*.215,0,1.43','s*.211,0,1.432').replace('s*.308,0,1.12','s*.263,0,1.117').replace('s*.315,.03,.87','s*.28,.016,.855')
old=old.replace('bpy.ops.object.mode_set(mode="OBJECT")','''    bone("Wrist_"+n,(s*.28,.016,.855),(s*.28,.016,.682),"Forearm_"+n)
    bone("Foot_"+n,(s*.112,0,.1),(s*.112,.167,.081),"Shin_"+n)
bpy.ops.object.mode_set(mode="OBJECT")''')
old=old.replace("name=('young_darkskinned_'","name=('young_darkskinned_'")
old=old[:old.index('sclera=')]
reference=(src/'sculpt.py').read_text()
reference=reference[reference.index('refs='):reference.index('sclera.')].replace('6:(548,253,676,198,666,347)','6:(552,240,678,191,660,337)')
def create(number):
 bpy.ops.wm.read_factory_settings(use_empty=True)
 scope=dict(src=src,__file__=__file__,number=number)
 exec(old,scope)
 exec(reference,scope)
 exec((src/'02_body.py').read_text(encoding="utf-8-sig"),scope)
 exec((src/'02_motion.py').read_text(encoding="utf-8-sig"),scope)
 bpy.context.scene.frame_set(1)
 bpy.ops.wm.save_as_mainfile(filepath=str(stage/f'z{number}.blend'),compress=True)
 bpy.ops.export_scene.gltf(filepath=str(stage/f'z{number}.glb'),export_format='GLB',export_animations=True,export_animation_mode='NLA_TRACKS')
 print('EXPORTED SUBJECT',number,flush=True)
nums=[int(n) for n in sys.argv[sys.argv.index('--')+1:]] if '--' in sys.argv else [1,2,6,7,8,9,10,11,12]
for i in nums:create(i)

