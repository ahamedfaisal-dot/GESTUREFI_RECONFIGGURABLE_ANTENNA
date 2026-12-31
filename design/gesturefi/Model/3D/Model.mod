'# MWS Version: Version 2019.0 - Sep 20 2018 - ACIS 28.0.2 -

'# length = mm
'# frequency = GHz
'# time = ns
'# frequency range: fmin = 1.5 fmax = 6.5
'# created = '[VERSION]2019.0|28.0.2|20180920[/VERSION]


'@ use template: Antenna - Planar_10.cfg

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
'set the units
With Units
    .Geometry "mm"
    .Frequency "GHz"
    .Voltage "V"
    .Resistance "Ohm"
    .Inductance "H"
    .TemperatureUnit  "Kelvin"
    .Time "ns"
    .Current "A"
    .Conductance "Siemens"
    .Capacitance "F"
End With

'----------------------------------------------------------------------------

Plot.DrawBox True

With Background
     .Type "Normal"
     .Epsilon "1.0"
     .Mu "1.0"
     .XminSpace "0.0"
     .XmaxSpace "0.0"
     .YminSpace "0.0"
     .YmaxSpace "0.0"
     .ZminSpace "0.0"
     .ZmaxSpace "0.0"
End With

With Boundary
     .Xmin "expanded open"
     .Xmax "expanded open"
     .Ymin "expanded open"
     .Ymax "expanded open"
     .Zmin "expanded open"
     .Zmax "expanded open"
     .Xsymmetry "none"
     .Ysymmetry "none"
     .Zsymmetry "none"
End With

' optimize mesh settings for planar structures

With Mesh
     .MergeThinPECLayerFixpoints "True"
     .RatioLimit "20"
     .AutomeshRefineAtPecLines "True", "6"
     .FPBAAvoidNonRegUnite "True"
     .ConsiderSpaceForLowerMeshLimit "False"
     .MinimumStepNumber "5"
     .AnisotropicCurvatureRefinement "True"
     .AnisotropicCurvatureRefinementFSM "True"
End With

With MeshSettings
     .SetMeshType "Hex"
     .Set "RatioLimitGeometry", "20"
     .Set "EdgeRefinementOn", "1"
     .Set "EdgeRefinementRatio", "6"
End With

With MeshSettings
     .SetMeshType "HexTLM"
     .Set "RatioLimitGeometry", "20"
End With

With MeshSettings
     .SetMeshType "Tet"
     .Set "VolMeshGradation", "1.5"
     .Set "SrfMeshGradation", "1.5"
End With

' change mesh adaption scheme to energy
' 		(planar structures tend to store high energy
'     	 locally at edges rather than globally in volume)

MeshAdaption3D.SetAdaptionStrategy "Energy"

' switch on FD-TET setting for accurate farfields

FDSolver.ExtrudeOpenBC "True"

PostProcess1D.ActivateOperation "vswr", "true"
PostProcess1D.ActivateOperation "yz-matrices", "true"

With FarfieldPlot
	.ClearCuts ' lateral=phi, polar=theta
	.AddCut "lateral", "0", "1"
	.AddCut "lateral", "90", "1"
	.AddCut "polar", "90", "1"
End With

'----------------------------------------------------------------------------

With MeshSettings
     .SetMeshType "Hex"
     .Set "Version", 1%
End With

With Mesh
     .MeshType "PBA"
End With

'set the solver type
ChangeSolverType("HF Time Domain")

'----------------------------------------------------------------------------




'@ define frequency range

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
Solver.FrequencyRange "1.5", "6.5"



'@ define material: EVA_foam

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Material
     .Reset
     .Name "EVA_foam"
     .Folder ""
     .FrqType "all"
     .Type "Normal"
     .SetMaterialUnit "GHz", "mm"
     .Epsilon "er_foam"
     .Mu "1.0"
     .Kappa "0.0"
     .TanD "tand_foam"
     .TanDFreq "2.45"
     .TanDGiven "True"
     .TanDModel "ConstTanD"
     .Colour "0.95", "0.85", "0.55"
     .Transparency "50"
     .Create
End With



'@ new component: antenna

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
Component.New "antenna"



'@ define brick: antenna:ground

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "ground"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-L/2+fl_in-fl_l1-fl_l2-fl_gap", "x_r"
     .Yrange "-Gy/2", "Gy/2"
     .Zrange "-t_m", "0"
     .Create
End With



'@ define brick: antenna:foam

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "foam"
     .Component "antenna"
     .Material "EVA_foam"
     .Xrange "-L/2+fl_in-fl_l1-fl_l2-fl_gap", "x_r"
     .Yrange "-Gy/2", "Gy/2"
     .Zrange "0", "h"
     .Create
End With



'@ define brick: antenna:patch

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "patch"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-L/2", "L/2"
     .Yrange "-W/2", "W/2"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define brick: antenna:cslot

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "cslot"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-cs_len/2", "cs_len/2"
     .Yrange "-cs_w/2", "cs_w/2"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ boolean subtract shapes: antenna:patch, antenna:cslot

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
Solid.Subtract "antenna:patch", "antenna:cslot"



'@ define brick: antenna:notch

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "notch"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-L/2", "-L/2+fl_in"
     .Yrange "yf-fl_w1/2-fl_ng", "yf+fl_w1/2+fl_ng"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ boolean subtract shapes: antenna:patch, antenna:notch

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
Solid.Subtract "antenna:patch", "antenna:notch"



'@ define brick: antenna:feed_wide

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "feed_wide"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-L/2+fl_in-fl_l1", "-L/2+fl_in"
     .Yrange "yf-fl_w1/2", "yf+fl_w1/2"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define brick: antenna:feed_narrow

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "feed_narrow"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-L/2+fl_in-fl_l1-fl_l2", "-L/2+fl_in-fl_l1"
     .Yrange "yf-fl_w2/2", "yf+fl_w2/2"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define brick: antenna:sma_flange

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "sma_flange"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-L/2+fl_in-fl_l1-fl_l2-fl_gap-t_m", "-L/2+fl_in-fl_l1-fl_l2-fl_gap"
     .Yrange "yf-6.35", "yf+6.35"
     .Zrange "-t_m", "sma_h"
     .Create
End With



'@ define brick: antenna:strip_p_left

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "strip_p_left"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-s_len_p/2", "d_pos-d_gap/2"
     .Yrange "W/2+s_gap_p", "W/2+s_gap_p+s_w"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define brick: antenna:strip_p_right

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "strip_p_right"
     .Component "antenna"
     .Material "PEC"
     .Xrange "d_pos+d_gap/2", "s_len_p/2"
     .Yrange "W/2+s_gap_p", "W/2+s_gap_p+s_w"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define brick: antenna:strip_n_left

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "strip_n_left"
     .Component "antenna"
     .Material "PEC"
     .Xrange "-s_len_n/2", "d_pos-d_gap/2"
     .Yrange "-W/2-s_gap_n-s_w", "-W/2-s_gap_n"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define brick: antenna:strip_n_right

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Brick
     .Reset
     .Name "strip_n_right"
     .Component "antenna"
     .Material "PEC"
     .Xrange "d_pos+d_gap/2", "s_len_n/2"
     .Yrange "-W/2-s_gap_n-s_w", "-W/2-s_gap_n"
     .Zrange "h", "h+t_m"
     .Create
End With



'@ define discrete port: 1

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With DiscretePort
     .Reset
     .PortNumber "1"
     .Type "SParameter"
     .Point1 "-L/2+fl_in-fl_l1-fl_l2-fl_gap", "yf", "h"
     .Point2 "-L/2+fl_in-fl_l1-fl_l2", "yf", "h"
     .Impedance "50"
     .Monitor "True"
     .Create
End With



'@ define lumped element: D1a

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With LumpedElement
     .Reset
     .SetName "D1a"
     .SetType "RLCSerial"
     .SetR "Ron"
     .SetL "Ls"
     .SetC "D1*1e-9+(1-D1)*Coff"
     .SetP1 "False", "d_pos-d_gap/2", "W/2+s_gap_p+0.25*s_w", "h"
     .SetP2 "False", "d_pos+d_gap/2", "W/2+s_gap_p+0.25*s_w", "h"
     .SetInvert "False"
     .SetMonitor "True"
     .Create
End With



'@ define lumped element: D1b

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With LumpedElement
     .Reset
     .SetName "D1b"
     .SetType "RLCSerial"
     .SetR "Ron"
     .SetL "Ls"
     .SetC "D1*1e-9+(1-D1)*Coff"
     .SetP1 "False", "d_pos-d_gap/2", "W/2+s_gap_p+0.75*s_w", "h"
     .SetP2 "False", "d_pos+d_gap/2", "W/2+s_gap_p+0.75*s_w", "h"
     .SetInvert "False"
     .SetMonitor "True"
     .Create
End With



'@ define lumped element: D2a

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With LumpedElement
     .Reset
     .SetName "D2a"
     .SetType "RLCSerial"
     .SetR "Ron"
     .SetL "Ls"
     .SetC "D2*1e-9+(1-D2)*Coff"
     .SetP1 "False", "d_pos-d_gap/2", "-W/2-s_gap_n-s_w+0.25*s_w", "h"
     .SetP2 "False", "d_pos+d_gap/2", "-W/2-s_gap_n-s_w+0.25*s_w", "h"
     .SetInvert "False"
     .SetMonitor "True"
     .Create
End With



'@ define lumped element: D2b

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With LumpedElement
     .Reset
     .SetName "D2b"
     .SetType "RLCSerial"
     .SetR "Ron"
     .SetL "Ls"
     .SetC "D2*1e-9+(1-D2)*Coff"
     .SetP1 "False", "d_pos-d_gap/2", "-W/2-s_gap_n-s_w+0.75*s_w", "h"
     .SetP2 "False", "d_pos+d_gap/2", "-W/2-s_gap_n-s_w+0.75*s_w", "h"
     .SetInvert "False"
     .SetMonitor "True"
     .Create
End With



'@ define farfield monitor: farfield (f=2.40)

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Monitor
     .Reset
     .Name "farfield (f=2.40)"
     .Dimension "Volume"
     .Domain "Frequency"
     .FieldType "Farfield"
     .Frequency "2.40"
     .Create
End With



'@ define farfield monitor: farfield (f=2.44)

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Monitor
     .Reset
     .Name "farfield (f=2.44)"
     .Dimension "Volume"
     .Domain "Frequency"
     .FieldType "Farfield"
     .Frequency "2.44"
     .Create
End With



'@ define farfield monitor: farfield (f=2.48)

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Monitor
     .Reset
     .Name "farfield (f=2.48)"
     .Dimension "Volume"
     .Domain "Frequency"
     .FieldType "Farfield"
     .Frequency "2.48"
     .Create
End With



'@ define farfield monitor: farfield (f=5.2)

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
With Monitor
     .Reset
     .Name "farfield (f=5.2)"
     .Dimension "Volume"
     .Domain "Frequency"
     .FieldType "Farfield"
     .Frequency "5.2"
     .Create
End With



'@ define time domain solver parameters

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
Mesh.SetCreator "High Frequency" 

With Solver 
     .Method "Hexahedral"
     .CalculationType "TD-S"
     .StimulationPort "All"
     .StimulationMode "All"
     .SteadyStateLimit "-40"
     .MeshAdaption "False"
     .AutoNormImpedance "False"
     .NormingImpedance "50"
     .CalculateModesOnly "False"
     .SParaSymmetry "False"
     .StoreTDResultsInCache  "False"
     .FullDeembedding "False"
     .SuperimposePLWExcitation "False"
     .UseSensitivityAnalysis "False"
End With


'@ set PBA version

'[VERSION]2019.0|28.0.2|20180920[/VERSION]
Discretizer.PBAVersion "2018092019"

