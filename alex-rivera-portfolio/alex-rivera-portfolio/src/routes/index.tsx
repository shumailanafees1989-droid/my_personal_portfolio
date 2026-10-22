import { createFileRoute } from "@tanstack/react-router";
import { useEffect } from "react";
import { pageHtml, pageScript } from "@/lib/page-content";

export const Route = createFileRoute("/")({
  head: () => ({
    meta: [
      { title: "Shumaila Nafees | AI Videos & Web Studio" },
      {
        name: "description",
        content:
          "Cinematic generative AI video productions and high-converting custom web experiences for brands and creators.",
      },
      { property: "og:title", content: "Shumaila Nafees | AI Videos & Web Studio" },
      {
        property: "og:description",
        content: "Creative AI videos and modern web solutions for brands and creators.",
      },
      { property: "og:type", content: "website" },
      { name: "twitter:card", content: "summary_large_image" },
    ],
  }),
  component: Index,
});

function Index() {
  useEffect(() => {
    // Expose the page's interaction helpers globally for inline handlers.
    const el = document.createElement("script");
    el.text = pageScript.replace(/function (\w+)\(/g, "window.$1 = function $1(");
    document.body.appendChild(el);
    return () => {
      el.remove();
    };
  }, []);

  return <div dangerouslySetInnerHTML={{ __html: pageHtml }} />;
}
