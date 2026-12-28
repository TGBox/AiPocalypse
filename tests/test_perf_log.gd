extends RefCounted

## The recording must count correctly, and must not cost anything while it is switched off.


func test_frame_times_are_summed_up() -> bool:
	var stats: FrameStats = FrameStats.new()
	for index: int in 99:
		stats.add(10.0)
	stats.add(110.0)
	return stats.count == 100 and is_equal_approx(stats.average(), 11.0) and stats.worst == 110.0 \
		and stats.percentile(0.95) <= 10.5 and stats.percentile(1.0) == 110.0 and absf(stats.fps() - 1000.0 / 11.0) < 0.01


func test_very_long_frames_are_not_lost() -> bool:
	var stats: FrameStats = FrameStats.new()
	stats.add(4000.0)
	return stats.worst == 4000.0 and stats.percentile(0.99) > 100.0 and FrameStats.new().percentile(0.95) == 0.0


func test_probe_only_counts_while_recording() -> bool:
	PerfProbe.clear()
	PerfProbe.end("path", PerfProbe.begin())
	PerfProbe.mark("Ort", "Ulm")
	var quiet: bool = PerfProbe.spent.is_empty() and PerfProbe.events.is_empty()
	PerfProbe.on = true
	PerfProbe.end("path", PerfProbe.begin())
	PerfProbe.end("path", PerfProbe.begin())
	PerfProbe.mark("Ort", "Ulm")
	var counted: bool = PerfProbe.calls["path"] == 2 and PerfProbe.events.size() == 1
	PerfProbe.on = false
	PerfProbe.clear()
	return quiet and counted


func test_ground_is_collected_into_one_shape() -> bool:
	var brush: Brush = Brush.new()
	brush.polygon(Painter.diamond(Vector2.ZERO), Color.RED)
	brush.line(Vector2.ZERO, Vector2(5, 0), Color.RED)
	brush.rect(Rect2(0, 0, 2, 2), Color.RED)
	return brush.shapes() == 6
