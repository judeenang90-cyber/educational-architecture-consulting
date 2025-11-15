Educational Architecture Consulting Smart Contract

Built with Clarity to model a simple educational architecture project tracker that captures design planning, space analysis, technology choices, and sustainability goals for schools.

Core functionality:
- Registers projects for individual schools with client principal, school name, location, and project scope.
- Adds design elements tagged by type (e.g., classroom layouts, learning environment features) and sustainability score.
- Defines space plans for specific rooms or zones with area measurements and capacity targets.
- Records technology integrations (e.g., smart boards, network infrastructure) with vendor details.

The contract uses incremental IDs for projects, design elements, and technology integrations, while space plans are keyed by project + space code for flexible retrieval. All writes are admin-gated so only the consulting firm can mutate project data.
