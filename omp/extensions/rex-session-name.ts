import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";
import { execFile } from "node:child_process";
import { basename, dirname } from "node:path";
import { promisify } from "node:util";

const run = promisify(execFile);

async function rex(...args: string[]): Promise<string> {
	return (await run("rex", args, { timeout: 5000 })).stdout;
}

async function rexJson<T>(...args: string[]): Promise<T> {
	return JSON.parse(await rex(...args, "--json")) as T;
}

interface Whoami {
	session_id?: string;
	window_id?: string;
}

interface SessionList {
	sessions: { session_id: string; label: string }[];
}

interface WindowList {
	label: string;
	windows: unknown[];
}

interface ClientList {
	clients: { client_id: string; info: { kind: string } }[];
}

// Ao iniciar uma sessão omp dentro do Rex, garante uma única sessão do Rex por repositório git:
// se já existe uma sessão com o nome da pasta do repositório, move esta aba para ela;
// senão, renomeia a sessão atual.
export default function (pi: ExtensionAPI) {
	pi.on("session_start", async (_event, ctx) => {
		if (!process.env.REX_BLOCK || ctx.agent.kind === "sub") return;

		// O diretório git comum é o mesmo para o checkout principal e todos os worktrees:
		// <repo>/.git em repositórios normais, <repo>.git em repositórios bare.
		let commonDir: string;
		try {
			commonDir = (
				await run("git", ["rev-parse", "--path-format=absolute", "--git-common-dir"], { cwd: ctx.cwd, timeout: 2000 })
			).stdout.trim();
		} catch {
			return; // fora de um repositório git: mantém o nome atual
		}
		const name =
			basename(commonDir) === ".git" ? basename(dirname(commonDir)) : basename(commonDir).replace(/\.git$/, "");

		try {
			const me = await rexJson<Whoami>("whoami");
			if (!me.session_id || !me.window_id) return;

			const { sessions } = await rexJson<SessionList>("ls");
			const target = sessions.find(s => s.label === name && s.session_id !== me.session_id);

			if (!target) {
				const current = sessions.find(s => s.session_id === me.session_id);
				if (current?.label !== name) await rex("session", "rename", me.session_id, name);
				return;
			}

			const { clients } = await rexJson<ClientList>("client", "ls", "-s", me.session_id);
			await rex("window", "move", me.window_id, "-s", me.session_id, "--to", target.session_id, "--focus");

			for (const client of clients) {
				if (client.info.kind !== "app") continue;
				try {
					await rex(
						"-C",
						client.client_id,
						"do",
						"session.select",
						`session_id=${target.session_id}`,
						`window_id=${me.window_id}`,
					);
				} catch (err) {
					ctx.ui.notify(`Aba movida para a sessão "${name}", mas o app não trocou de sessão: ${(err as Error).message}`, "warning");
				}
			}

			const source = await rexJson<WindowList>("window", "ls", "-s", me.session_id);
			if (source.windows.length === 0) await rex("kill", me.session_id);
		} catch (err) {
			ctx.ui.notify(`rex: falha ao organizar a sessão "${name}": ${(err as Error).message}`, "warning");
		}
	});
}
