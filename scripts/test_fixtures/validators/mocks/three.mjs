class Vec3 {
  constructor(x = 0, y = 0, z = 0) {
    this.x = x;
    this.y = y;
    this.z = z;
  }
  set(x, y, z) {
    this.x = x;
    this.y = y;
    this.z = z;
    return this;
  }
  copy(v) {
    this.x = v.x;
    this.y = v.y;
    this.z = v.z;
    return this;
  }
  clone() {
    return new Vec3(this.x, this.y, this.z);
  }
  add(v) {
    this.x += v.x;
    this.y += v.y;
    this.z += v.z;
    return this;
  }
  lerpVectors() {
    return this;
  }
}

class Obj3D {
  constructor() {
    this.position = new Vec3();
    this.rotation = new Vec3();
    this.up = new Vec3(0, 1, 0);
    this.children = [];
  }
  add(c) {
    this.children.push(c);
  }
  remove() {}
  traverse(fn) {
    fn(this);
    this.children.forEach((c) => c.traverse?.(fn));
  }
  updateProjectionMatrix() {}
  dispose() {}
}

export const Vector3 = Vec3;
export const Color = class {
  constructor() {}
};
export const Scene = Obj3D;
export const Group = class extends Obj3D {
  clear() {
    this.children = [];
  }
};
export const Mesh = class extends Obj3D {
  constructor(g, m) {
    super();
    this.isMesh = true;
    this.geometry = g;
    this.material = m;
    this.scale = { setScalar() {} };
  }
  lookAt() {}
};
export const BoxGeometry = Obj3D;
export const CylinderGeometry = Obj3D;
export const ConeGeometry = Obj3D;
export const SphereGeometry = Obj3D;
export const RingGeometry = Obj3D;
export const BufferGeometry = class extends Obj3D {
  constructor() {
    super();
    this.attributes = { position: { count: 36 } };
    this.boundingBox = {
      min: new Vec3(-10, 0, -10),
      max: new Vec3(10, 20, 10),
      getCenter: (v) => v.set(0, 10, 0),
      getSize: (v) => v.set(20, 20, 20),
    };
  }
  setAttribute(k, v) {
    this.attributes[k] = v;
  }
  computeVertexNormals() {}
  computeBoundingBox() {}
  rotateX() {}
  translate() {}
};
export const BufferAttribute = class {
  constructor(arr, itemSize) {
    this.array = arr;
    this.itemSize = itemSize;
    this.count = arr.length / itemSize;
  }
};
export const MeshStandardMaterial = class {
  constructor(o) {
    Object.assign(this, o);
  }
  dispose() {}
};
export const MeshBasicMaterial = class {
  constructor(o) {
    Object.assign(this, o);
  }
  dispose() {}
};
export const SRGBColorSpace = "srgb";
export const GridHelper = class extends Obj3D {
  constructor() {
    super();
    this.material = {};
  }
};
export const ArrowHelper = Obj3D;
export const Box3 = class {
  constructor(min, max) {
    this.min = min;
    this.max = max;
  }
};
export const Box3Helper = Obj3D;
export const HemisphereLight = Obj3D;
export const DirectionalLight = Obj3D;
export const PerspectiveCamera = Obj3D;
export const OrthographicCamera = class extends Obj3D {
  constructor() {
    super();
    this.isOrthographicCamera = true;
    this.zoom = 1;
  }
};
export const Plane = class {
  constructor() {
    this.constant = 1000;
  }
};
export const PMREMGenerator = class {
  fromScene() {
    return { texture: {} };
  }
  dispose() {}
};
export const WebGLRenderer = class {
  constructor() {
    this.domElement = {};
  }
  setPixelRatio() {}
  setSize() {}
  setAnimationLoop() {}
  render() {}
};
export const ACESFilmicToneMapping = 1;
export const DoubleSide = 2;
export const FrontSide = 0;
export const MathUtils = {
  degToRad: (d) => (d * Math.PI) / 180,
  lerp: (a, b, t) => a + (b - a) * t,
};
export const OrbitControls = class {
  constructor() {
    this.target = new Vec3();
  }
  update() {}
};
export const STLLoader = class {
  load(url, onLoad) {
    onLoad(new BufferGeometry());
  }
  parse() {
    return new BufferGeometry();
  }
};
export const RoomEnvironment = Obj3D;
