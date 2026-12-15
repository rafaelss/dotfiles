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

interface NewSession {
	session_id: string;
	initial_windows: { window_id: string }[];
}

// Ao iniciar uma sessão omp dentro do Rex, garante uma única sessão do Rex por repositório git:
// se já existe uma sessão com o nome da pasta do repositório, move esta aba para ela;
// se esta aba é a única da sessão atual, renomeia a sessão;
// senão, cria uma sessão nova com o nome do repositório e move esta aba para ela,
// para não roubar a sessão das outras abas.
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
			const current = sessions.find(s => s.session_id === me.session_id);
			if (current?.label === name) return;

			const source = await rexJson<WindowList>("window", "ls", "-s", me.session_id);
			let targetId = sessions.find(s => s.label === name)?.session_id;
			let placeholderWindowId: string | undefined;

			if (!targetId) {
				if (source.windows.length <= 1) {
					await rex("session", "rename", me.session_id, name);
					return;
				}
				// `rex new` sempre cria uma aba com um terminal; ela é fechada depois que esta aba chega.
				const created = await rexJson<NewSession>("new", name, "--cwd", ctx.cwd);
				targetId = created.session_id;
				placeholderWindowId = created.initial_windows[0]?.window_id;
			}

			const { clients } = await rexJson<ClientList>("client", "ls", "-s", me.session_id);
			await rex("window", "move", me.window_id, "-s", me.session_id, "--to", targetId, "--focus");
			if (placeholderWindowId) await rex("window", "close", placeholderWindowId, "-s", targetId);

			for (const client of clients) {
				if (client.info.kind !== "app") continue;
				try {
					await rex(
						"-C",
						client.client_id,
						"do",
						"session.select",
						`session_id=${targetId}`,
						`window_id=${me.window_id}`,
					);
				} catch (err) {
					ctx.ui.notify(`Aba movida para a sessão "${name}", mas o app não trocou de sessão: ${(err as Error).message}`, "warning");
				}
			}

			const remaining = await rexJson<WindowList>("window", "ls", "-s", me.session_id);
			if (remaining.windows.length === 0) await rex("kill", me.session_id);
		} catch (err) {
			ctx.ui.notify(`rex: falha ao organizar a sessão "${name}": ${(err as Error).message}`, "warning");
		}
	});
}
