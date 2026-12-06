# Play the AFW Tanoa pilot

From the fork root, build the game source with HEMTT 1.23.1. Arma 3 with Apex and CBA_A3 must be installed through Steam.

~~~powershell
$fork = (Resolve-Path .).Path
Push-Location A3A
hemtt build
Pop-Location
New-Item -ItemType Directory -Force Tools/AFW/.afw-local | Out-Null
@{RepositoryPath=$fork} | ConvertTo-Json | Set-Content Tools/AFW/.afw-local/upstream.json
& ./Tools/AFW/scripts/Start-SoloPilot.ps1 -DeployOnly
~~~

Double-click **Start-SoloPilot.cmd** in this folder. Choose LAN, Tanoa, **Antistasi Ultimate - Tanoa**, then **Default Commander**. In a fresh game enable **Future Warfare district pilot** under Basic Parameters. **Future Warfare solo test** adds optional travel from HQ. **Field contracts** is on the HQ map board. The default launcher also detects installed equipment providers. The baseline shortcut uses CBA_A3 and the packed fork. Steam supplies third-party assets separately.

The private companion installation uses these same launcher names and its own local configuration. Existing players should continue using that installation. Each launcher's deployment pointer, profiles, saves, fitting-room draft and logs live under its own ignored .afw-local directory. Restore them from your private backup when recovering a workstation. Source control contains the code and build configuration. It cannot restore a played campaign or a fitted character.

### Promote the saved fitting-room kit

From the game fork, run the following before building. Supply the companion directory that owns the fitting profile.

~~~powershell
& ./Tools/AFW/scripts/Import-PmcFieldDraft.ps1 -ProjectRoot 'D:\Projects\Antistasi-Future-Warfare'
~~~

Review and commit the change to `A3A/addons/afw_district/pmcFieldDraft.sqf`, then build and deploy. This file contains the ten loadout slots only. A fresh PMC receives that issue. At HQ, **Reissue PMC Field Draft** applies it to an existing operator and keeps their equipped backpack and its cargo. Loading a saved operator retains their saved inventory. Missing equipment uses the fitting-room resolver; a checkout with an empty template uses its existing sponsor kit.

The companion handbook is distributed separately as **AFW-Developer-Handbook.zip**. In a companion installation its entry point is **docs/handbook/README.md**. The build and launcher instructions on this page work directly from the fork.

### The road to Nasua

With the district pilot enabled, open **Field contracts** at HQ while the northern post is operating and the Nasua spares run is still available. Sela offers **Open the road to Nasua** and **Observe the Nasua turning**. An observation goes to Sela through **Local actions** while the observer has a clear view of the patrol. Sela keeps the spares booked. Once the patrol gives up the turning, Sela and Koa can deliver the spares in **LR CL01** when free. The dispatch entry in the field tablet and the supplier ledger show the current state. A completed shipment or previous northern handover remains valid in an older save.

### Without orders

You can leave HQ without opening Field contracts. When the northern post needs relief at the Nasua workshop turning, a district truck can travel from La Rochelle. Harbour Watch can choose the workshop opening even while you are on a different job. Go to **Local actions** for a first-hand sighting. In the same menu, **Mark a possible destination** lets you put a team hypothesis on the map.

At HQ, **Supplier & gear → Sign out field camera** issues the team’s one camera. Face the road, dismount and choose **Local actions → Set up field camera**. In daylight a visible passing vehicle can produce a time, grid, category and heading on the field tablet. **Recover field camera** picks it up.

At Toma’s shop in Momea and Ema’s desk at Nasua workshop, ask for the quad keys before borrowing. An owner who saw an unpermitted driver can call La Rochelle. Return the quad to its stand and speak to the duty officer to settle the complaint.

### The next shift

LR 17 can return from Nasua for fuel and inspection after the relief pair completes its patrol. The station needs the same vehicle and two available crew. A wounded return, another commitment or a handover can keep it parked.

At HQ choose **Supplier & gear → Sign out or recharge balloon**. At the roadside use **Local actions → Raise tethered balloon**. The kit observes a wider daylight approach for six active minutes. Read the source and time on your field tablet. **Share entry** lets you relay a selected sighting or a marked hypothesis to Harbour Watch. Their reply explains whether they can leave their current duty. **Recover balloon kit** packs the tether at its anchor. A spent kit can be recharged at HQ.
