(() => {
  const slug = new URLSearchParams(location.search).get("xa");

  const style = document.createElement("style");
  style.textContent = `
    .infographic{margin:12px 0 0;background:linear-gradient(135deg,#ffffff 0%,#eef7f3 100%);border:1px solid var(--line);border-radius:18px;box-shadow:var(--shadow);padding:18px 20px}
    .infographic .ig-kicker{font-size:12px;font-weight:800;letter-spacing:.08em;text-transform:uppercase;color:var(--accent)}
    .infographic .ig-title{font-size:27px;line-height:1.15;font-weight:850;color:var(--deep);margin:3px 0 4px}
    .infographic .ig-sub{color:var(--muted);font-size:14.5px;line-height:1.5;max-width:820px}
    .infographic .ig-kpis{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin:14px 0}
    .infographic .ig-kpi{background:rgba(255,255,255,.82);border:1px solid var(--line);border-radius:13px;padding:10px 12px}
    .infographic .ig-num{font-size:20px;line-height:1.2;font-weight:850;color:var(--accent2);white-space:nowrap}
    .infographic .ig-lbl{font-size:12.5px;line-height:1.35;color:var(--muted);margin-top:3px}
    .infographic .ig-charttitle{font-weight:800;color:var(--deep);margin:2px 0 7px}
    .infographic .ig-bar{display:flex;height:18px;overflow:hidden;border:1px solid var(--line);border-radius:999px;background:#fff}
    .infographic .ig-seg{min-width:3px}
    .infographic .ig-legend{display:flex;flex-wrap:wrap;gap:6px 14px;margin-top:8px;font-size:13px;color:var(--muted)}
    .infographic .ig-dot{display:inline-block;width:9px;height:9px;border-radius:50%;margin-right:5px}
    .infographic .ig-points{display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-top:14px}
    .infographic .ig-point{background:rgba(255,255,255,.72);border-top:3px solid var(--accent);border-radius:0 0 12px 12px;padding:9px 11px;font-size:13.5px;line-height:1.45}
    .infographic .ig-point b{display:block;color:var(--deep);margin-bottom:2px}
    .infographic .ig-src{font-size:12px;color:var(--muted);margin-top:11px}
    @media(max-width:700px){.infographic{padding:15px}.infographic .ig-title{font-size:23px}.infographic .ig-kpis{grid-template-columns:repeat(2,1fr)}.infographic .ig-points{grid-template-columns:1fr}.infographic .ig-num{font-size:18px}}
  `;
  document.head.appendChild(style);

  const esc = value => String(value ?? "").replace(/[&<>"']/g, c => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
  }[c]));
  const fmt = (value, unit = "") => {
    if (value === null || value === undefined || value === "") return "Chưa công bố";
    const number = Number(value);
    if (!Number.isFinite(number)) return esc(value);
    return number.toLocaleString("vi-VN", {
      minimumFractionDigits: Number.isInteger(number) ? 0 : 2,
      maximumFractionDigits: 2
    }) + (unit ? " " + unit : "");
  };
  const parseVi = value => Number(String(value).replace(/\./g, "").replace(",", "."));
  const fact = indicator => DB.facts.find(item => item.indicator === indicator);
  const factAny = indicators => indicators.map(fact).find(Boolean);

  function chartHtml(title, segments) {
    const valid = segments.filter(segment => Number.isFinite(segment[1]) && segment[1] > 0);
    if (!valid.length) return "";
    return `<div class="ig-charttitle">${esc(title)}</div>
      <div class="ig-bar" role="img" aria-label="${esc(title)}">${valid.map(segment =>
        `<div class="ig-seg" style="width:${segment[1]}%;background:${segment[2]}"></div>`).join("")}</div>
      <div class="ig-legend">${valid.map(segment =>
        `<span><i class="ig-dot" style="background:${segment[2]}"></i>${esc(segment[0])} <b>${fmt(segment[1]) + "%"}</b></span>`).join("")}</div>`;
  }

  function provinceData() {
    const area = fact("area_km2");
    const population = fact("population");
    const density = factAny(["population_density_derived", "population_density", "population_density_calc"]);
    const units = fact("commune_level_units");
    const growth = fact("grdp_growth_2025");
    const structure = fact("grdp_structure_2025");
    const text = structure ? structure.value_text : "";
    const percentAfter = label => {
      const match = text.match(new RegExp(label + "[^0-9]*([0-9]+,[0-9]+)%", "i"));
      return match ? parseVi(match[1]) : NaN;
    };
    return {
      title: "Quảng Ngãi có gì?",
      sub: "Từ biển Lý Sơn, Dung Quất đến cao nguyên Măng Đen và vùng biên giới.",
      kpis: [
        [fmt(area?.value_numeric, "km²"), "Diện tích tự nhiên"],
        [fmt(population?.value_numeric), "Dân số trung bình 2025"],
        [fmt(density?.value_numeric), "Người/km²"],
        [fmt(units?.value_numeric), "Xã, phường, đặc khu"]
      ],
      chartTitle: "Cơ cấu GRDP ước tính năm 2025",
      segments: [
        ["Công nghiệp – xây dựng", percentAfter("công nghiệp\\s*-\\s*xây dựng"), "#0e7a5f"],
        ["Dịch vụ", percentAfter("dịch vụ"), "#e69b18"],
        ["Nông, lâm, thủy sản", percentAfter("nông, lâm nghiệp và thủy sản"), "#65a30d"],
        ["Thuế sản phẩm trừ trợ cấp", percentAfter("thuế sản phẩm trừ trợ cấp sản phẩm"), "#64748b"]
      ],
      points: [
        ["Tăng trưởng", `GRDP năm 2025 ước tăng ${fmt(growth?.value_numeric) + "%"}.`],
        ["Công nghiệp", "Dung Quất là cực công nghiệp trọng điểm của tỉnh."],
        ["Không gian", "Biển đảo, đồng bằng, miền núi và cao nguyên trong cùng một tỉnh."]
      ],
      source: "Số liệu năm 2025 · Nguồn: Niên giám thống kê tỉnh Quảng Ngãi."
    };
  }

  function communeData() {
    const area = fact("area_km2");
    const population = fact("population");
    const density = factAny(["population_density_calc", "population_density", "mat_do_dan_so_tinh"]);
    const land = fact("land_use_by_type");
    const cropCount = DB.facts.filter(item => item.indicator.startsWith("cay_trong_")).length;
    const text = land ? land.value_text : "";
    const total = land?.value_numeric ? Number(land.value_numeric) : NaN;
    const hectaresAfter = label => {
      const match = text.match(new RegExp(label + "\\s+([0-9.]+,[0-9]+)\\s+ha", "i"));
      return match ? parseVi(match[1]) : NaN;
    };
    const forestry = hectaresAfter("lâm nghiệp");
    const agriculture = hectaresAfter("sản xuất nông nghiệp");
    const special = hectaresAfter("chuyên dùng");
    const homestead = hectaresAfter("đất ở");
    const other = total - forestry - agriculture - special - homestead;
    const share = value => Number.isFinite(total) && total > 0 ? value / total * 100 : NaN;
    const ordinary = item => item && typeof item.indicator === "string" &&
      !item.indicator.startsWith("du_an_") &&
      !item.indicator.startsWith("nang_luong_") &&
      !item.indicator.startsWith("cay_trong_");
    const shorten = (value, limit = 190) => {
      const clean = String(value || "").replace(/\s+/g, " ").trim();
      if (clean.length <= limit) return clean;
      const cut = clean.slice(0, limit);
      const stop = Math.max(cut.lastIndexOf(". "), cut.lastIndexOf("; "), cut.lastIndexOf(", "));
      return (stop > 90 ? cut.slice(0, stop) : cut.trim()) + "…";
    };
    const pick = section => {
      const candidates = DB.facts.filter(item => item.section === section && ordinary(item) && item.value_text);
      return candidates.find(item => item.value_text.length <= 230) || candidates[0] || null;
    };
    const geography = DB.facts.find(item => item.section === 1 && ordinary(item) &&
      /giáp|nằm|phía|địa hình|sông|biển|núi|cao nguyên/i.test(item.value_text || ""));
    const name = DB.location && DB.location.name ? DB.location.name : "Địa phương";
    const points = [
      ["Kinh tế", pick(3)],
      ["Văn hóa – xã hội", pick(4)],
      ["Đặc điểm nổi bật", pick(5)]
    ].filter(item => item[1]).map(item => [item[0], shorten(item[1].value_text)]);
    const remember = DB.profile && Array.isArray(DB.profile.five_things_to_remember)
      ? DB.profile.five_things_to_remember : [];
    while (points.length < 3 && remember.length > points.length) {
      points.push(["Điều cần nhớ", shorten(remember[points.length])]);
    }
    let sub = geography ? shorten(geography.value_text, 220) :
      name + " thuộc tỉnh Quảng Ngãi, địa giới hành chính từ 01/7/2025.";
    if (slug === "mo-duc") {
      sub = "Đồng bằng ven biển phía Đông tỉnh, phía Tây có núi, sông Thoa chảy qua địa bàn.";
      points.splice(0, points.length,
        ["Kinh tế", "Tổng giá trị sản phẩm năm 2025 ước đạt hơn 1.491 tỷ đồng."],
        ["Văn hóa", "Quê hương Thủ tướng Phạm Văn Đồng, có khu lưu niệm của ông."],
        ["Điểm nhấn", "Sông Thoa, cây đa di sản, lễ hội ngày mùa và lễ hội úp nơm."]);
    }
    return {
      title: name + " có gì?",
      sub,
      kpis: [
        [fmt(area?.value_numeric, "km²"), "Diện tích tự nhiên"],
        [fmt(population?.value_numeric), "Dân số trung bình 2025"],
        [fmt(density?.value_numeric), "Người/km²"],
        [fmt(cropCount), "Cây trồng có số liệu"]
      ],
      chartTitle: "Cơ cấu đất đến 31/12/2025",
      segments: [
        ["Lâm nghiệp", share(forestry), "#65a30d"],
        ["Sản xuất nông nghiệp", share(agriculture), "#e69b18"],
        ["Đất chuyên dùng", share(special), "#0e7a5f"],
        ["Đất ở", share(homestead), "#c2413b"],
        ["Loại đất khác", share(other), "#64748b"]
      ],
      points,
      source: "Số liệu năm 2025 · Nguồn: Niên giám thống kê tỉnh Quảng Ngãi và hồ sơ địa phương."
    };
  }

  function render() {
    if (document.getElementById("infographicMau")) return true;
    if (typeof DB === "undefined" || !DB.location || !Array.isArray(DB.facts) || !DB.facts.length) return false;
    if (slug && DB.location.slug !== slug) return false;
    if (!slug && DB.location.slug !== "quang-ngai") return false;

    const data = slug ? communeData() : provinceData();
    const section = document.createElement("section");
    section.id = "infographicMau";
    section.className = "infographic";
    section.setAttribute("aria-label", "Infographic " + data.title);
    section.innerHTML = `
      <div class="ig-kicker">Infographic địa phương</div>
      <div class="ig-title">${esc(data.title)}</div>
      <div class="ig-sub">${esc(data.sub)}</div>
      <div class="ig-kpis">${data.kpis.map(item =>
        `<div class="ig-kpi"><div class="ig-num">${esc(item[0])}</div><div class="ig-lbl">${esc(item[1])}</div></div>`).join("")}</div>
      ${chartHtml(data.chartTitle, data.segments)}
      <div class="ig-points">${data.points.map(item =>
        `<div class="ig-point"><b>${esc(item[0])}</b>${esc(item[1])}</div>`).join("")}</div>
      <div class="ig-src">${esc(data.source)}</div>`;

    const statsBar = document.getElementById("statsBar");
    if (!statsBar) return false;
    statsBar.insertAdjacentElement("afterend", section);
    statsBar.hidden = true;
    statsBar.style.display = "none";
    return true;
  }

  let attempts = 0;
  const timer = setInterval(() => {
    attempts += 1;
    if (render() || attempts >= 80) clearInterval(timer);
  }, 250);
})();
