extends Node3D
# Bake static terrain, cliffs and vegetation into a single coloured mesh.
var st := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var epoch := 0
var noise := FastNoiseLite.new()
var sea := Color("12989d")

func at(x: float,z: float) -> float:
	var bank := absf(z-9-4*sin(.16*x))
	var edge := maxf(absf(x),absf(z))
	var h := noise.get_noise_2d(x,z)
	if epoch==0: return -1.7+h*.94
	return -.86+h*.38-(1.0-smoothstep(0.0,3.0,bank))*.63+maxf(edge-35,0)*(.23+.2*h)

func tri(a: Vector3,b: Vector3,c: Vector3,color: Color):
	var n := (c-a).cross(b-a).normalized()
	st.set_normal(n)
	st.set_color(color)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func taper(a: Vector3,b: Vector3,r: float,t: float,color: Color,sides:=6):
	var dir := (b-a).normalized()
	var u := dir.cross(Vector3.RIGHT).normalized()
	var v := dir.cross(u)
	for i in sides:
		var theta := TAU*i/sides
		var p := u*cos(theta)+v*sin(theta)
		var q := p.rotated(dir,TAU/sides)
		var col := color.lightened(rng.randf_range(0,.08))
		tri(a+p*r,b+p*t,a+q*r,col)
		if t>0: tri(a+q*r,b+p*t,b+q*t,col)

func build(s: int):
	epoch = s
	rng.seed = 1782+s
	noise.frequency = .071
	noise.fractal_octaves = 4
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 100:
		for j in 100:
			var x := i-50
			var z := j-50
			var a := Vector3(x,at(x,z),z)
			var b := Vector3(x+1,at(x+1,z),z)
			var c := Vector3(x+1,at(x+1,z+1),z+1)
			var d := Vector3(x,at(x,z+1),z+1)
			var f := clampf(.5+noise.get_noise_2d(x+145,z)*.82,0,1)
			var col := Color(["052749","176758","7d543c","233754"][s]).lerp(Color(["108484","9eca59","e6ab55","586d9b"][s]),f)
			if s>0 and absf(z-9-4*sin(.16*x))<2.8: col = Color("d7b678")
			tri(a,b,c,col)
			tri(a,c,d,col.lightened(.025))
	for i in 52:
		var p := Vector3(0,-2,48+rng.randf_range(0,7)).rotated(Vector3.UP,i*TAU/52)
		var h := rng.randf_range(6,19)
		var peak := p+Vector3(1,h,0)
		taper(p,peak,8,.01,Color("3c607e"),8)
		if s and h>13: taper(p.lerp(peak,.7),peak,2.52,0,Color("f9dac9"),8)
	for i in 4700:
		var x := rng.randf_range(-37,37)
		var z := rng.randf_range(-37,37)
		var p := Vector3(x,at(x,z)-.06,z)
		if s>0 and absf(z-9-4*sin(.16*x))<2.6: continue
		var h := rng.randf_range(.24,.62)
		if s==0:
			if i%6==0:
				for k in 4:
					var v := Vector3(rng.randf_range(-.4,.4),h*2,rng.randf_range(-.4,.4))
					taper(p,p+v,.095,.044,Color("20a49d"),4)
					taper(p+v,p+v+Vector3.UP*.19,.093,0,Color("ffa779") if x>0 else Color("cda4ff"),5)
			else: tri(p,p+Vector3(.1,h,0),p+Vector3(.13,0,.12),Color("2da9a7"))
		elif s==3:
			if i%25==0:
				taper(p,p+Vector3.UP*h,.32,.32,Color("415476"))
				taper(p+Vector3.UP*h,p+Vector3.UP*(h+.16),.32,0,Color("63f6fd"))
		elif i%28==0 and p.length()>4:
			var size := rng.randf_range(.65,1.42)
			var bark := Color("624446")
			taper(p,p+Vector3.UP*1.6*size,.19,.09,bark)
			var leaf := Color("126453") if s==1 else Color("aa462f")
			for k in 3:
				var base := p+Vector3.UP*(.83+k*.48)*size
				taper(base,base+Vector3.UP*size*1.48,size*(1.04-.19*k),0,leaf.lightened(.12*k),8)
		else:
			var col := Color("99d76e") if s==1 else Color("ffcb69")
			for k in 3:
				var v := Vector3(.14,0,.03).rotated(Vector3.UP,k*2.1)
				tri(p,p+v,p+Vector3.UP*h+v*1.5,col)
			if i%11==0: taper(p+Vector3.UP*h,p+Vector3.UP*(h+.17),.15,0,Color("ffabba"))
	var land := MeshInstance3D.new()
	land.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = .93
	land.material_override = mat
	add_child(land)
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(94,94)
	water.mesh = plane
	water.position.y = .92 if s==0 else -1.02
	var fx := ShaderMaterial.new()
	fx.shader = load("res://water.gdshader")
	fx.set_shader_parameter("ocean",s==0)
	water.material_override = fx
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
