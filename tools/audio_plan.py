"""Offline brief generator. Intentionally does not contact the provider or touch credentials."""
from pathlib import Path
import json,re
root=Path(__file__).resolve().parents[1]
src=root/'src/shared'
out=root/'docs/audio_manifest.json'
old=json.loads(out.read_text()) if out.exists() else {}
if any(e.get('sfxmint_id') or e.get('roblox_id') for e in old.get('recordings',[])):
 raise RuntimeError('Merge generated results manually before rebuilding the plan')
rows=[]
def add(bus,key,source,seconds,trigger,takes=1,loop=False):
 key=re.sub('[^a-z0-9]+','_',key.lower()).strip('_')
 if bus=='Music':
  prompt=f'Original instrumental fantasy adventure score for {trigger}. {source}. Build a short four-note rising call, then answer quietly in a lower octave. Warm acoustic room, restrained bass, clear space for creature calls and footsteps. No voice, samples or familiar themes. About {seconds}s. '+('Seamless bar-aligned loop, no fade or final crash.' if loop else 'One shot with a resolved natural tail.')
 else:
  prompt=f'BEASTBOUND, {trigger}. {source}. '+('Wide stereo, low intensity, natural depth and distant detail. No foreground events or periodic pulses. Match spectral balance and phase at the seam. Continuous loop' if loop else 'One shot, centered, crisp onset. Preserve a soft tapered tail without clicks, music or clipping')+f'. {seconds}s. {takes} take(s), vary timing and timbre slightly at consistent loudness.'
 assert len(prompt)<=400,(key,len(prompt))
 rows.append(dict(name=key,group=bus,prompt=prompt,requested_seconds=seconds,duration=None,variations=takes,loop=loop,trigger=trigger,sfxmint_id=None,roblox_id=None,engine_path=None,status='awaiting_generation'))
zones=re.findall('name="([^"]+)",short=',(src/'Atlas.luau').read_text())
assert len(zones)==7
for z,m,a in zip(zones,['82 BPM felt piano, plucked lute, homecoming','94 BPM reed flute, muted hand drum, curious','74 BPM glass harp and airy alto flute, lunar','72 BPM horn fifths, bowed bass, patient','86 BPM broken dulcimer rhythms, solemn','108 BPM skin drums and pizzicato, restless','116 BPM low strings, bronze drum and horns, tense'],['brook under a mill wheel, linen and distant swallows','soft oak leaf canopy, twig creak, two thrushes','damp reeds, light cave wind and glassy moth wings','thin wind around cliffs with fine granular snow','sand brushing limestone, distant arch resonance','dry seed pods rustling across tall grass and dust','low thermal updraft, moving gravel and distant thunder']):
 add('Music','zone '+z,m,30,z+' exploration',loop=True)
 add('Ambience','bed '+z,a,20,z+' ambient bed',loop=True)
for key,m in {'menu':'88 BPM warm cello and music box, expectant','combat':'128 BPM syncopated drums and staccato viola, urgent','boss':'144 BPM heavy frame drums, majestic brass answers','bond':'72 BPM felt harp and muted strings, very quiet to leave timing cues exposed','story':'76 BPM solo cello and distant high bells, reflective','victory':'112 BPM rising brass fanfare and bells, joyful','defeat':'66 BPM muted felt piano and a gentle unresolved fourth'}.items():
 add('Music',key,m,30,key,loop=key not in ('victory','defeat'))
for k,d in [('Rain','soft drops on broad leaves and distant wet soil'),('Mist','airy hollow reeds, still water and a distant breeze'),('Clear','high clear wind over open grassland')]:add('Ambience','weather '+k,d,15,k+' weather',loop=True)
for k,d in {'hover':'tiny soft bamboo bead brushed sideways','click':'two felt-backed maple pieces tapping, firm','confirm':'bright rising pair of muted silver notes','back':'low rounded wooden latch falling','error':'two soft descending clay taps, gentle warning','open':'folded canvas unfurl with light brass hinge','close':'felt journal cover closing softly','select':'single confident seed click','notification':'small resonant bronze bowl, polite and clear'}.items():add('UI','ui '+k,d,.55,'interface '+k,2)
for material in ['dry grass','wet sand','slate','oak boards','powder snow','shallow water','packed dirt']:
 add('SFX','step '+material,'leather boot heel then toe on '+material+', moderate running weight',.45,'footfall on '+material,3)
 add('SFX','impact '+material,'heavy animal paw meets '+material+', firm low thump, scattering grains',.55,'impact on '+material,3)
for k in ['jump','land','climb','mount','swim','block','parry','dodge','counter','ultimate','critical','damage taken','burn','freeze','shock','poison','bleed','summon','acknowledge','level up','evolution','bait','ration','lasso','progress','success','failure','pickup','relic','gate','trade','quest','boss arrival','stagger','dissolve','heal']:
 add('SFX',k,'Layer a short hide drum transient and a carved cedar knock with '+('a gentle glass overtone, uplifting' if k in ['heal','summon','level up','success','gate','quest','evolution','pickup'] else 'a mid-strength airy cloth sweep and muted earth resonance'),1.1,k.replace('_',' ')+' action',3 if k in ['land','damage taken','dodge','progress','block'] else 1)
for k in ['Common','Uncommon','Rare','Epic','Legendary','Mythic']:
 add('SFX','reveal '+k,'Rising spun-brass chime and a quiet rounded low harp accent, celebratory',1.6,k+' discovery')
for name,kind in [('Bolt','electric air snap'),('Mend','green wood resonance'),('Rush','fast fabric cut'),('Burst','expanding pressure wave')]+re.findall(r'name="([^"]+)",kind="([^"]+)"',(src/'Config.luau').read_text()):
 add('SFX','ability '+name,kind+' contour with polished stone tap, bright and decisive, fast release',.82,name+' cast',2)
for element,source in [('fire','hot resin crackle'),('ice','pitched ice splinters'),('lightning','sharp arc and bass release'),('nature','twisting vines'),('light','crystal resonance'),('dark','damped sub pulse'),('poison','soft bubbling liquid')]:add('SFX','element '+element,source+' with snappy impact and short tail, medium force',.7,element+' contact',3)
animals=(src/'Bestiary.luau').read_text().split('catalog=[[')[1].split(']]')[0].strip().splitlines()
assert len(animals)==180
for line in animals:
 species,body,coat,size,temper,family,feature=line.split()
 for ev,gesture in {'idle':'quiet paired breaths','alert':'sharp rising call','attack':'forceful exhale and forward rush','hurt':'short startled chirp, gentle','death':'falling exhale dissolving into air','tame':'soft friendly answered trill'}.items():
  add('Voice',species+' '+ev,f'{body} body at {size}% scale, {feature} rustle, {family} resonance. {gesture}. Wordless, small soft, rare airy',1.2,species+' '+ev,3 if ev in ['attack','idle','hurt'] else 2)
assert len(rows)==len({x['name'] for x in rows})
doc=dict(provider='SFXMint',license=dict(source='https://sfxmint.com/terms',checked='2026-12-14',scope='Generated with credits for own commercial games. No standalone redistribution, public audio repository or sound pack. Not CC0. Confirm private asset permissions before upload.'),last_known_ai_sounds_left=0,generated=0,mix='Music sits under effects. Audition loop boundaries over ten repeats. Validate peaks below -1 dBTP, one-shots around -14 LUFS and quieter music beds. Store private masters outside Git. Record moderation and tests before assigning IDs.',recordings=rows)
out.write_text(json.dumps(doc,indent=2)+'\n')
print(len(rows),sum(r['variations'] for r in rows),max(len(r['prompt']) for r in rows))
