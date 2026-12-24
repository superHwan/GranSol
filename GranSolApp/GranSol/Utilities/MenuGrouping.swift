//
//  MenuGrouping.swift

func groupMenuByCategory(_ menu: [MenuItem]) -> [MenuSection] {
    return Dictionary(grouping: menu) { // Dictionary<MenuCategory, [MenuItem]>
            $0.category // key
        }
        .map { (key, value) in
            MenuSection(category: key, items: value)
        }
        .sorted {
            $0.category.rawValue < $1.category.rawValue // 升序
        }
}
