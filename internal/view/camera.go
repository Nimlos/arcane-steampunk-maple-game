package view

// Camera returns the top-left corner, in map pixels, of the part of a mapW by
// mapH pixel map that the world viewport shows, so that the point (x, y) is
// centered in it. The camera stops at the map's edges. On an axis where the
// map is smaller than the viewport, it centers the map.
func Camera(x, y, mapW, mapH int) (cx, cy int) {
	return axis(x, mapW, WorldWidth), axis(y, mapH, WorldHeight)
}

func axis(center, size, view int) int {
	if size <= view {
		return (size - view) / 2
	}
	return max(0, min(center-view/2, size-view))
}
