import { useState, useEffect, useRef } from 'react';
import { ChevronRight } from 'lucide-react';

const websites = [
  {
    url: 'https://automark.lt/',
    name: 'Automark.lt',
    description: 'Auto parts & services website',
    pages: 1,
    timeline: '2 days',
    package: 'Basic'
  },
  {
    url: 'https://loquacious-gumdrop-0e7ec7.netlify.app/',
    name: 'Chinese Restaurant',
    description: 'Restaurant website',
    pages: 5,
    timeline: '4 days',
    package: 'Standard'
  }
];

export function PortfolioShowcase() {
  const [isVisible, setIsVisible] = useState(false);
  const [currentPage, setCurrentPage] = useState(0);
  const [isFlipping, setIsFlipping] = useState(false);
  const [flipDirection, setFlipDirection] = useState<'next' | 'prev'>('prev');
  const [isHovering, setIsHovering] = useState(false);
  const sectionRef = useRef<HTMLDivElement>(null);
  const autoFlipTimerRef = useRef<NodeJS.Timeout | null>(null);

  useEffect(() => {
    const observer = new IntersectionObserver(
      (entries) => {
        entries.forEach((entry) => {
          if (entry.isIntersecting) {
            setIsVisible(true);
          }
        });
      },
      {
        threshold: 0.3,
      }
    );

    if (sectionRef.current) {
      observer.observe(sectionRef.current);
    }

    return () => {
      if (sectionRef.current) {
        observer.unobserve(sectionRef.current);
      }
    };
  }, []);

  const handleFlip = () => {
    if (isFlipping) return;
    setFlipDirection('prev');
    setIsFlipping(true);

    setTimeout(() => {
      setCurrentPage((prev) => (prev + 1) % websites.length);
      setIsFlipping(false);
    }, 1200);
  };

  useEffect(() => {
    if (!isVisible || websites.length <= 1) return;

    if (autoFlipTimerRef.current) {
      clearTimeout(autoFlipTimerRef.current);
    }

    if (!isHovering) {
      autoFlipTimerRef.current = setTimeout(() => {
        handleFlip();
      }, 4000);
    }

    return () => {
      if (autoFlipTimerRef.current) {
        clearTimeout(autoFlipTimerRef.current);
      }
    };
  }, [isVisible, isHovering, currentPage]);

  const currentWebsite = websites[currentPage];
  const nextWebsite = websites[(currentPage + 1) % websites.length];

  return (
    <section
      ref={sectionRef}
      className="py-20 relative overflow-hidden"
    >
      <div className="absolute inset-0 bg-gradient-to-br from-gray-50 via-teal-50/30 to-orange-50/40"></div>
      <div className="absolute inset-0 bg-[radial-gradient(circle_at_20%_30%,rgba(20,184,166,0.08),transparent_50%)]"></div>
      <div className="absolute inset-0 bg-[radial-gradient(circle_at_80%_70%,rgba(251,146,60,0.06),transparent_50%)]"></div>

      <div className="max-w-[1400px] mx-auto px-6 sm:px-8 lg:px-12 relative z-10">
        <div className="text-center mb-16">
          <div className="inline-flex items-center gap-2 bg-teal/20 text-teal px-4 py-2 rounded-full mb-6 border border-teal/30">
            <span className="text-sm font-semibold">Sites we've made</span>
          </div>
          <h2 className="font-heading font-bold text-4xl sm:text-5xl text-navy mb-4">
            Real Projects, Real Results
          </h2>
          <p className="text-xl text-gray-700 max-w-2xl mx-auto">
            Check out some of the websites we've crafted for our clients
          </p>
        </div>

        <div className="max-w-6xl mx-auto relative">
          <div
            className="relative"
            style={{
              perspective: '3000px',
              perspectiveOrigin: '50% 50%'
            }}
          >
            <button
              onClick={() => handleFlip()}
              disabled={isFlipping}
              className="absolute right-0 top-1/2 -translate-y-1/2 translate-x-16 z-50 p-4 rounded-full bg-white hover:bg-gray-50 shadow-2xl transition-all hover:scale-110 disabled:opacity-50 disabled:cursor-not-allowed group"
              aria-label="Next website"
            >
              <ChevronRight className="w-8 h-8 text-navy group-hover:text-teal transition-colors" />
            </button>

            <div
              className="relative mx-auto"
              style={{
                transformStyle: 'preserve-3d',
                transform: isVisible ? 'scale(1)' : 'scale(0.85)',
                opacity: isVisible ? 1 : 0,
                transition: 'all 0.8s ease-out',
              }}
              onMouseEnter={() => setIsHovering(true)}
              onMouseLeave={() => setIsHovering(false)}
            >
              <div className="relative" style={{ transformStyle: 'preserve-3d' }}>
                <div
                  className="relative bg-gradient-to-br from-amber-50 to-amber-100 rounded-r-2xl overflow-hidden"
                  style={{
                    transformStyle: 'preserve-3d',
                    boxShadow: `
                      20px 0 40px -10px rgba(0, 0, 0, 0.3),
                      40px 0 80px -20px rgba(0, 0, 0, 0.2),
                      -10px 0 20px -5px rgba(0, 0, 0, 0.1),
                      inset -8px 0 12px -8px rgba(0, 0, 0, 0.3),
                      inset 0 0 0 1px rgba(255, 255, 255, 0.5)
                    `,
                    borderLeft: '3px solid rgba(139, 92, 46, 0.3)',
                  }}
                >
                  <div
                    className="absolute left-0 top-0 bottom-0 w-12 pointer-events-none z-10"
                    style={{
                      background: 'linear-gradient(to right, rgba(0,0,0,0.15) 0%, rgba(0,0,0,0.08) 40%, transparent 100%)',
                    }}
                  ></div>

                  <div
                    className="absolute left-3 top-0 bottom-0 w-px bg-amber-700/20"
                  ></div>
                  <div
                    className="absolute left-6 top-0 bottom-0 w-px bg-amber-700/15"
                  ></div>
                  <div
                    className="absolute left-9 top-0 bottom-0 w-px bg-amber-700/10"
                  ></div>

                  <div className="relative p-8 pl-16">
                    <div className="bg-white rounded-xl overflow-hidden shadow-2xl border-2 border-gray-200">
                      <div className="aspect-[16/10] bg-gradient-to-br from-gray-50 to-gray-100 flex items-center justify-center overflow-hidden">
                        <iframe
                          src={currentWebsite.url}
                          className="w-full h-full border-0"
                          title={`${currentWebsite.name} Website`}
                          loading="lazy"
                          sandbox="allow-scripts allow-same-origin"
                        ></iframe>
                      </div>

                      <div className="bg-gradient-to-br from-white to-gray-50 p-6 border-t border-gray-200">
                        <div className="flex items-center justify-between">
                          <div className="flex items-center gap-6">
                            <div>
                              <p className="text-xs text-gray-500 uppercase tracking-wider mb-1">
                                Pages
                              </p>
                              <p className="font-semibold text-navy text-lg">{currentWebsite.pages}</p>
                            </div>
                            <div>
                              <p className="text-xs text-gray-500 uppercase tracking-wider mb-1">
                                Timeline
                              </p>
                              <p className="font-semibold text-navy text-lg">{currentWebsite.timeline}</p>
                            </div>
                            <div>
                              <p className="text-xs text-gray-500 uppercase tracking-wider mb-1">
                                Package
                              </p>
                              <p className="font-semibold text-teal text-lg">{currentWebsite.package}</p>
                            </div>
                          </div>
                          <span className="text-sm text-gray-600 font-medium bg-gray-100 px-4 py-2 rounded-full">
                            {currentPage + 1} / {websites.length}
                          </span>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>

                <div
                  className="absolute left-0 top-0 bottom-0 w-full origin-left pointer-events-none"
                  style={{
                    transformStyle: 'preserve-3d',
                    transform: isFlipping ? 'rotateY(180deg)' : 'rotateY(0deg)',
                    transition: 'transform 1.2s cubic-bezier(0.645, 0.045, 0.355, 1.000)',
                    zIndex: isFlipping ? 20 : -1,
                  }}
                >
                  <div
                    className="absolute inset-0 bg-gradient-to-br from-amber-100 to-amber-200 rounded-r-2xl"
                    style={{
                      backfaceVisibility: 'hidden',
                      boxShadow: `
                        20px 0 40px -10px rgba(0, 0, 0, 0.4),
                        40px 0 80px -20px rgba(0, 0, 0, 0.3),
                        -10px 0 20px -5px rgba(0, 0, 0, 0.15),
                        inset -8px 0 12px -8px rgba(0, 0, 0, 0.4)
                      `,
                      borderLeft: '3px solid rgba(139, 92, 46, 0.4)',
                    }}
                  >
                    <div
                      className="absolute left-0 top-0 bottom-0 w-16 pointer-events-none"
                      style={{
                        background: 'linear-gradient(to right, rgba(0,0,0,0.2) 0%, rgba(0,0,0,0.1) 40%, transparent 100%)',
                      }}
                    ></div>
                  </div>

                  <div
                    className="absolute inset-0 bg-gradient-to-br from-amber-50 to-amber-100 rounded-r-2xl overflow-hidden"
                    style={{
                      backfaceVisibility: 'hidden',
                      transform: 'rotateY(-180deg)',
                      boxShadow: `
                        20px 0 40px -10px rgba(0, 0, 0, 0.3),
                        40px 0 80px -20px rgba(0, 0, 0, 0.2),
                        -10px 0 20px -5px rgba(0, 0, 0, 0.1),
                        inset -8px 0 12px -8px rgba(0, 0, 0, 0.3)
                      `,
                      borderLeft: '3px solid rgba(139, 92, 46, 0.3)',
                    }}
                  >
                    <div className="relative p-8 pl-16">
                      <div className="bg-white rounded-xl overflow-hidden shadow-2xl border-2 border-gray-200">
                        <div className="aspect-[16/10] bg-gradient-to-br from-gray-50 to-gray-100 flex items-center justify-center overflow-hidden">
                          <iframe
                            src={nextWebsite.url}
                            className="w-full h-full border-0"
                            title={`${nextWebsite.name} Website`}
                            loading="lazy"
                            sandbox="allow-scripts allow-same-origin"
                          ></iframe>
                        </div>

                        <div className="bg-gradient-to-br from-white to-gray-50 p-6 border-t border-gray-200">
                          <div className="flex items-center justify-between">
                            <div className="flex items-center gap-6">
                              <div>
                                <p className="text-xs text-gray-500 uppercase tracking-wider mb-1">
                                  Pages
                                </p>
                                <p className="font-semibold text-navy text-lg">{nextWebsite.pages}</p>
                              </div>
                              <div>
                                <p className="text-xs text-gray-500 uppercase tracking-wider mb-1">
                                  Timeline
                                </p>
                                <p className="font-semibold text-navy text-lg">{nextWebsite.timeline}</p>
                              </div>
                              <div>
                                <p className="text-xs text-gray-500 uppercase tracking-wider mb-1">
                                  Package
                                </p>
                                <p className="font-semibold text-teal text-lg">{nextWebsite.package}</p>
                              </div>
                            </div>
                          </div>
                        </div>
                      </div>
                    </div>
                  </div>
                </div>

                <div
                  className="absolute -left-8 top-0 bottom-0 w-8 bg-gradient-to-r from-amber-800/80 to-amber-700/80 rounded-l-lg"
                  style={{
                    boxShadow: `
                      -5px 0 15px -5px rgba(0, 0, 0, 0.5),
                      inset 2px 0 4px rgba(255, 255, 255, 0.3),
                      inset -2px 0 4px rgba(0, 0, 0, 0.3)
                    `,
                  }}
                >
                  <div className="h-full flex flex-col justify-center items-center gap-3 py-8">
                    {Array.from({ length: 40 }).map((_, i) => (
                      <div
                        key={i}
                        className="w-5 h-px bg-amber-900/40"
                      ></div>
                    ))}
                  </div>
                </div>
              </div>

              <div
                className="absolute -bottom-3 left-0 right-0 h-3 bg-gradient-to-b from-black/20 to-transparent blur-md rounded-full"
                style={{ transform: 'translateZ(-20px)' }}
              ></div>
            </div>
          </div>
        </div>

        <div className="text-center mt-20">
          <p className="text-gray-700 mb-6 text-lg">
            Want to see your project here? Let's make it happen.
          </p>
          <a
            href="/draw"
            className="inline-flex items-center gap-2 bg-gradient-to-r from-orange to-coral text-white px-8 py-4 rounded-lg font-semibold hover:shadow-2xl hover:scale-105 transition-all duration-300"
          >
            Start Your Project
          </a>
        </div>
      </div>
    </section>
  );
}
