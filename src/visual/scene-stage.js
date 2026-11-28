/**
 * Interactive 3D WebGL Studio Stage (Three.js, vendored).
 * Designed natively for Hayami Glass Lab's cold-white architectural atrium:
 * sculptural pearlescent glass manifolds, HGL phase chromaticity, crisp
 * architectural horizon grid, smooth damped OrbitControls, and dual-canvas
 * support (Hero specimen + Full Interactive Studio).
 */

import * as THREE from "../../assets/vendor/three/build/three.webgpu.min.js";
import { OrbitControls } from "../../assets/vendor/three/addons/controls/OrbitControls.js";

/**
 * HGL harmonious phase ramp (never muddy rainbow; calibrated to HGL atrium palette):
 * Signal Cyan (#14B8DC) → Iris (#6F66F2) → Coral (#F2545B) → Amber (#FFB41F) → Mint (#27C9A0) → Signal Cyan
 */
const HGL_RAMP = [
  new THREE.Color(0x14b8dc),
  new THREE.Color(0x6f66f2),
  new THREE.Color(0xf2545b),
  new THREE.Color(0xffb41f),
  new THREE.Color(0x27c9a0),
  new THREE.Color(0x14b8dc),
];

function sampleHGLColor(t, target) {
  const wrapped = ((t % 1) + 1) % 1;
  const scaled = wrapped * (HGL_RAMP.length - 1);
  const idx = Math.floor(scaled);
  const frac = scaled - idx;
  const c0 = HGL_RAMP[idx];
  const c1 = HGL_RAMP[Math.min(idx + 1, HGL_RAMP.length - 1)];
  return target.copy(c0).lerp(c1, frac);
}

function buildVertexColorBuffer(phases, tintColor = null, tintMix = 0) {
  const colors = new Float32Array(phases.length * 3);
  const tmp = new THREE.Color();
  const tint = tintColor ? new THREE.Color(tintColor) : null;
  for (let i = 0; i < phases.length; i++) {
    sampleHGLColor(phases[i], tmp);
    if (tint && tintMix > 0) tmp.lerp(tint, tintMix);
    colors[i * 3] = tmp.r;
    colors[i * 3 + 1] = tmp.g;
    colors[i * 3 + 2] = tmp.b;
  }
  return colors;
}

function createStudioRenderer(container, { alpha = false, antialias = true } = {}) {
  // Always use WebGLRenderer backend inside three.webgpu.min.js (forceWebGL: true)
  // for universal 60fps compatibility across macOS/iOS Safari, Chrome, Firefox, and headless Chromium.
  const renderer = new THREE.WebGPURenderer({
    antialias,
    alpha,
    forceWebGL: true,
    powerPreference: "high-performance",
  });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));
  renderer.setSize(container.clientWidth || 640, container.clientHeight || 480, false);
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.06;
  container.textContent = "";
  container.appendChild(renderer.domElement);
  return renderer;
}

function createStudioLights(scene) {
  const hemi = new THREE.HemisphereLight(0xffffff, 0xe8edf5, 1.45);
  scene.add(hemi);

  const key = new THREE.DirectionalLight(0xffffff, 1.55);
  key.position.set(5.5, 7.5, 6.2);
  scene.add(key);

  const rimCyan = new THREE.DirectionalLight(0xbdebf7, 0.95);
  rimCyan.position.set(-6.0, 3.0, -4.5);
  scene.add(rimCyan);

  const fillIris = new THREE.DirectionalLight(0xd9d4fb, 0.72);
  fillIris.position.set(3.0, -5.0, -5.0);
  scene.add(fillIris);
}

function createArchitecturalGrid() {
  const group = new THREE.Group();
  const grid = new THREE.GridHelper(10, 20, 0xd2d2d7, 0xe8e8ee);
  grid.position.y = -2.15;
  grid.material.transparent = true;
  grid.material.opacity = 0.62;
  group.add(grid);

  // Subtle coordinate origin crosshair ring
  const ringGeo = new THREE.RingGeometry(1.78, 1.8, 96);
  const ringMat = new THREE.MeshBasicMaterial({
    color: 0x14b8dc,
    side: THREE.DoubleSide,
    transparent: true,
    opacity: 0.24,
  });
  const ring = new THREE.Mesh(ringGeo, ringMat);
  ring.rotation.x = -Math.PI / 2;
  ring.position.y = -2.14;
  group.add(ring);
  return group;
}

function disposeGroup(group) {
  while (group.children.length > 0) {
    const child = group.children[0];
    group.remove(child);
    if (child.geometry) child.geometry.dispose();
    if (child.material) {
      if (Array.isArray(child.material)) child.material.forEach((m) => m.dispose());
      else child.material.dispose();
    }
  }
}

export class CalabiYauStage {
  constructor(container, { isHero = false, showGrid = true, autoRotate = true } = {}) {
    this.container = container;
    this.isHero = isHero;
    this.disposed = false;
    this.ready = false;
    this.isVisible = true;

    this.scene = new THREE.Scene();
    if (!isHero) {
      this.scene.background = new THREE.Color(0xf8f9fb);
      this.scene.fog = new THREE.Fog(0xf8f9fb, 11, 24);
    }

    const w = container.clientWidth || 640;
    const h = container.clientHeight || 480;
    this.camera = new THREE.PerspectiveCamera(isHero ? 36 : 38, w / h, 0.05, 100);
    this.camera.position.set(isHero ? 3.8 : 4.35, isHero ? 2.45 : 2.65, isHero ? 4.4 : 4.9);

    this.renderer = createStudioRenderer(container, { alpha: isHero });
    createStudioLights(this.scene);

    if (showGrid) {
      this.grid = createArchitecturalGrid();
      this.scene.add(this.grid);
    }

    this.rootGroup = new THREE.Group();
    this.scene.add(this.rootGroup);

    this.controls = new OrbitControls(this.camera, this.renderer.domElement);
    this.controls.enableDamping = true;
    this.controls.dampingFactor = 0.06;
    this.controls.enablePan = !isHero;
    this.controls.enableZoom = !isHero;
    this.controls.autoRotate = autoRotate;
    this.controls.autoRotateSpeed = isHero ? 1.15 : 0.65;
    this.controls.minDistance = 1.1;
    this.controls.maxDistance = 13.5;

    this.cameraGoal = null;
    this.crossFadeMeshes = { parentMat: null, childMat: null };
    this.selectedPatchIndex = null;
    this.branchMeshes = [];

    this._onResize = () => this.resize();
    this._ro = new ResizeObserver(() => this.resize());
    this._ro.observe(container);

    if ("IntersectionObserver" in window) {
      this._io = new IntersectionObserver(
        (entries) => {
          this.isVisible = entries.some((e) => e.isIntersecting);
        },
        { threshold: 0.01 }
      );
      this._io.observe(container);
    }

    this.clock = new THREE.Clock();
    this._initAndStart();
  }

  async _initAndStart() {
    try {
      await this.renderer.init();
      this.ready = true;
      this._animate();
    } catch (err) {
      console.error("Three.js renderer init failed:", err);
    }
  }

  resize() {
    if (this.disposed) return;
    const w = Math.max(1, this.container.clientWidth);
    const h = Math.max(1, this.container.clientHeight);
    this.camera.aspect = w / h;
    this.camera.updateProjectionMatrix();
    this.renderer.setSize(w, h, false);
  }

  setAutoRotate(enabled) {
    this.controls.autoRotate = Boolean(enabled);
  }

  flyTo(position, target = [0, 0, 0]) {
    this.cameraGoal = {
      pos: new THREE.Vector3(...position),
      target: new THREE.Vector3(...target),
      t: 0,
    };
  }

  /**
   * Renders the Laurent mirror fiber X₀ = W_κ⁻¹(λ) as two translucent pearlescent
   * glass branches plus delicate architectural iso-wireframe contours.
   */
  showLaurentSlice(slice, { showWireframe = true, highlightCenter = null } = {}) {
    disposeGroup(this.rootGroup);
    this.branchMeshes = [];
    this.crossFadeMeshes = { parentMat: null, childMat: null };

    const branchTints = [0x14b8dc, 0x6f66f2];
    for (let b = 0; b < slice.branches.length; b++) {
      const br = slice.branches[b];
      const geo = new THREE.BufferGeometry();
      geo.setAttribute("position", new THREE.BufferAttribute(br.positions, 3));
      geo.setAttribute(
        "color",
        new THREE.BufferAttribute(buildVertexColorBuffer(br.phases, branchTints[b], 0.34), 3)
      );
      geo.setIndex(new THREE.BufferAttribute(br.indices, 1));
      geo.computeVertexNormals();

      const mat = new THREE.MeshPhysicalMaterial({
        vertexColors: true,
        roughness: 0.22,
        metalness: 0.04,
        clearcoat: 0.85,
        clearcoatRoughness: 0.14,
        transparent: true,
        opacity: b === 0 ? 0.88 : 0.72,
        side: THREE.DoubleSide,
      });

      const mesh = new THREE.Mesh(geo, mat);
      mesh.userData = { branchIndex: b };
      this.rootGroup.add(mesh);
      this.branchMeshes.push(mesh);

      if (showWireframe) {
        const wireMat = new THREE.MeshBasicMaterial({
          color: b === 0 ? 0x087494 : 0x4b41d6,
          wireframe: true,
          transparent: true,
          opacity: 0.11,
        });
        const wire = new THREE.Mesh(geo.clone(), wireMat);
        this.rootGroup.add(wire);
      }
    }

    if (highlightCenter) {
      const markerGeo = new THREE.SphereGeometry(0.065, 24, 24);
      const markerMat = new THREE.MeshStandardMaterial({
        color: 0xffb41f,
        emissive: 0xffb41f,
        emissiveIntensity: 0.35,
        roughness: 0.2,
      });
      const marker = new THREE.Mesh(markerGeo, markerMat);
      marker.position.set(...highlightCenter);
      this.rootGroup.add(marker);
    }

    this._centerAndNormalize(this.isHero ? 2.45 : 2.85);
  }

  /**
   * Renders all 25 phase-labelled patches of the Fermat quintic cross-section
   * z₁⁵ + z₂⁵ = 1 in luminous iridescent studio glass facets.
   */
  showFermatQuintic(slice, { selectedBranch = null, showWireframe = true } = {}) {
    disposeGroup(this.rootGroup);
    this.branchMeshes = [];
    this.crossFadeMeshes = { parentMat: null, childMat: null };
    this.selectedPatchIndex = selectedBranch;

    for (const br of slice.branches) {
      const geo = new THREE.BufferGeometry();
      geo.setAttribute("position", new THREE.BufferAttribute(br.positions, 3));
      geo.setAttribute("color", new THREE.BufferAttribute(buildVertexColorBuffer(br.phases), 3));
      geo.setIndex(new THREE.BufferAttribute(br.indices, 1));
      geo.computeVertexNormals();

      const isSelected = selectedBranch === br.branchIndex;
      const isDimmed = selectedBranch !== null && !isSelected;

      const mat = new THREE.MeshPhysicalMaterial({
        vertexColors: true,
        roughness: isSelected ? 0.14 : 0.24,
        metalness: 0.05,
        clearcoat: 0.9,
        clearcoatRoughness: 0.12,
        transparent: true,
        opacity: isDimmed ? 0.22 : isSelected ? 0.98 : 0.88,
        side: THREE.DoubleSide,
      });

      const mesh = new THREE.Mesh(geo, mat);
      mesh.userData = { branchIndex: br.branchIndex, k1: br.k1, k2: br.k2 };
      this.rootGroup.add(mesh);
      this.branchMeshes.push(mesh);

      if (showWireframe && (!isDimmed || isSelected)) {
        const wireMat = new THREE.MeshBasicMaterial({
          color: isSelected ? 0x1d1d1f : 0x424245,
          wireframe: true,
          transparent: true,
          opacity: isSelected ? 0.34 : 0.09,
        });
        const wire = new THREE.Mesh(geo.clone(), wireMat);
        this.rootGroup.add(wire);
      }
    }

    this._centerAndNormalize(this.isHero ? 2.5 : 2.95);
  }

  /**
   * Renders the Local 1/D Pullback Microscope:
   * Parent patch X₀ (aqua wireframe + translucent shell) overlaid with the
   * rescaled child inverse branch D · Δw on X₁ (iris/signal smooth surface),
   * proving visual congruence in normalized logarithmic coordinates.
   */
  showLocalPullbackPatch(patch, { crossFade = 0.55 } = {}) {
    disposeGroup(this.rootGroup);
    this.branchMeshes = [];

    // Parent surface X₀ (log chart Δw)
    const parentGeo = new THREE.BufferGeometry();
    parentGeo.setAttribute("position", new THREE.BufferAttribute(patch.parentPositions, 3));
    parentGeo.setIndex(new THREE.BufferAttribute(patch.indices, 1));
    parentGeo.computeVertexNormals();

    const parentWireMat = new THREE.MeshBasicMaterial({
      color: 0x14b8dc,
      wireframe: true,
      transparent: true,
      opacity: 0.92 - crossFade * 0.45,
    });
    const parentWire = new THREE.Mesh(parentGeo, parentWireMat);
    this.rootGroup.add(parentWire);

    const parentFillMat = new THREE.MeshPhysicalMaterial({
      color: 0x14b8dc,
      roughness: 0.2,
      clearcoat: 0.8,
      transparent: true,
      opacity: (1 - crossFade) * 0.62 + 0.14,
      side: THREE.DoubleSide,
      polygonOffset: true,
      polygonOffsetFactor: 1,
      polygonOffsetUnits: 1,
    });
    const parentFill = new THREE.Mesh(parentGeo.clone(), parentFillMat);
    this.rootGroup.add(parentFill);

    // Rescaled child surface X₁ (D · Δw_child)
    const childGeo = new THREE.BufferGeometry();
    childGeo.setAttribute("position", new THREE.BufferAttribute(patch.childPositions, 3));
    childGeo.setAttribute(
      "color",
      new THREE.BufferAttribute(buildVertexColorBuffer(patch.phases, 0x6f66f2, 0.45), 3)
    );
    childGeo.setIndex(new THREE.BufferAttribute(patch.indices, 1));
    childGeo.computeVertexNormals();

    const childMat = new THREE.MeshPhysicalMaterial({
      vertexColors: true,
      roughness: 0.18,
      metalness: 0.06,
      clearcoat: 0.95,
      clearcoatRoughness: 0.1,
      transparent: true,
      opacity: 0.18 + crossFade * 0.8,
      side: THREE.DoubleSide,
      polygonOffset: true,
      polygonOffsetFactor: -1,
      polygonOffsetUnits: -1,
    });
    const childMesh = new THREE.Mesh(childGeo, childMat);
    // Tiny visual offset along normal prevented — exact overlay shows zero-error congruence!
    this.rootGroup.add(childMesh);

    // Center anchor dot
    const anchorGeo = new THREE.SphereGeometry(0.018, 20, 20);
    const anchorMat = new THREE.MeshStandardMaterial({
      color: 0x27c9a0,
      emissive: 0x27c9a0,
      emissiveIntensity: 0.4,
    });
    const anchor = new THREE.Mesh(anchorGeo, anchorMat);
    this.rootGroup.add(anchor);

    this.crossFadeMeshes = { parentMat: parentFillMat, parentWireMat, childMat };
    this._centerAndNormalize(2.9);
  }

  setCrossFade(alpha) {
    const { parentMat, parentWireMat, childMat } = this.crossFadeMeshes;
    if (parentMat) parentMat.opacity = (1 - alpha) * 0.62 + 0.14;
    if (parentWireMat) parentWireMat.opacity = 0.92 - alpha * 0.45;
    if (childMat) childMat.opacity = 0.18 + alpha * 0.8;
  }

  _centerAndNormalize(targetSize) {
    this.rootGroup.position.set(0, 0, 0);
    this.rootGroup.scale.set(1, 1, 1);
    this.rootGroup.rotation.set(0, 0, 0);
    this.rootGroup.updateMatrixWorld(true);

    const box = new THREE.Box3().setFromObject(this.rootGroup);
    if (box.isEmpty()) return;
    const center = box.getCenter(new THREE.Vector3());
    const size = box.getSize(new THREE.Vector3());
    const maxDim = Math.max(size.x, size.y, size.z, 1e-4);
    const scale = targetSize / maxDim;
    this.rootGroup.scale.setScalar(scale);
    this.rootGroup.position.copy(center).multiplyScalar(-scale);
    this.rootGroup.updateMatrixWorld(true);
  }

  _animate() {
    if (this.disposed) return;
    requestAnimationFrame(() => this._animate());

    if (this.cameraGoal) {
      this.cameraGoal.t = Math.min(1, this.cameraGoal.t + 0.08);
      const ease = 1 - Math.pow(1 - this.cameraGoal.t, 3);
      this.camera.position.lerp(this.cameraGoal.pos, ease * 0.22);
      this.controls.target.lerp(this.cameraGoal.target, ease * 0.22);
      if (
        this.camera.position.distanceTo(this.cameraGoal.pos) < 0.02 &&
        this.controls.target.distanceTo(this.cameraGoal.target) < 0.02
      ) {
        this.cameraGoal = null;
      }
    }

    this.controls.update();
    if (this.ready && this.isVisible) {
      this.renderer.render(this.scene, this.camera);
    }
  }

  dispose() {
    this.disposed = true;
    this._ro.disconnect();
    this._io?.disconnect();
    disposeGroup(this.rootGroup);
    this.controls.dispose();
    this.renderer.dispose();
  }
}
