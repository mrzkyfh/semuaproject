import { AppShell } from "@/components/app-shell";
import { roadmap } from "@/lib/roadmap";

export default function RoadmapPage() {
  return (
    <AppShell>
      <section className="roadmap">
        {roadmap.map((phase) => (
          <article className="roadmap-card" key={phase.number}>
            <header className="roadmap-head">
              <span className="roadmap-num" style={{ background: phase.color }}>
                {phase.number}
              </span>
              <h2>{phase.title}</h2>
              <span className="muted">{phase.duration}</span>
            </header>
            {phase.sections.map((section) => (
              <section className="roadmap-section" key={section.title}>
                <h3>{section.title}</h3>
                {section.tasks.map(([text, tag, done]) => (
                  <label className="task-row" key={text}>
                    <input defaultChecked={done} type="checkbox" />
                    <span>{text}</span>
                    <span className={`tag ${tag.toLowerCase()}`}>{tag}</span>
                  </label>
                ))}
              </section>
            ))}
          </article>
        ))}
      </section>
    </AppShell>
  );
}
