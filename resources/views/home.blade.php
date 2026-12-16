<div class="max-w-2xl mx-auto">
    <h1 class="text-3xl font-bold mt-8">Latest Chirps</h1>

    <div class="card bg-base-100 shadow mt-8">
        <div class="card-body">
            <form method="POST" action="/chirps">
                @csrf
                <div class="form-control w-full">
                    <textarea
                        name="message"
                        placeholder="What's on your mind?"
                        class="textarea textarea-bordered w-full resize-none @error('message') textarea-error @enderror"
                        rows="4"
                        maxlength="255"
                        required
                    >{{ old('message') }}</textarea>

                    @error('message')
                        <div class="label">
                            <span class="label-text-alt text-error">{{ $message }}</span>
                        </div>
                    @enderror
                </div>

                <div class="mt-4 flex items-center justify-end">
                    <button type="submit" class="btn btn-primary btn-sm">
                        Chirp
                    </button>
                </div>
            </form>
        </div>
    </div>

    <div class="space-y-4 mt-8">
        @forelse ($chirps as $chirp)
            <div class="card bg-base-100">
                <div class="card-body">
                    <div class="flex space-x-3">
                        <div class="avatar">
                            <div class="size-10 rounded-full">
                                <img src="{{ $chirp.avatar_url }}"
                                    alt="{{ $chirp.user_name }}'s avatar" class="rounded-full" />
                            </div>
                        </div>

                        <div class="flex-1 min-w-0">
                            <div class="flex items-center justify-between">
                                <div class="flex items-center space-x-1">
                                    <p class="text-sm font-semibold">
                                        {{ $chirp.user_name }}
                                    </p>
                                    <span class="text-base-content/60">·</span>
                                    <p class="text-sm text-base-content/60">
                                        {{ $chirp.created_at_human }}
                                    </p>
                                    @if($chirp.edited)
                                        <span class="text-base-content/60">·</span>
                                        <span class="text-sm text-base-content/60 italic">edited</span>
                                    @endif
                                </div>

                                @if($chirp.can_manage)
                                    <div class="flex gap-1">
                                        <a href="/chirps/{{ $chirp.id }}/edit" class="btn btn-ghost btn-xs">
                                            Edit
                                        </a>
                                        <form method="POST" action="/chirps/{{ $chirp.id }}">
                                            @csrf
                                            @method('DELETE')
                                            <button type="submit"
                                                onclick="return confirm('Are you sure you want to delete this chirp?')"
                                                class="btn btn-ghost btn-xs text-error">
                                                Delete
                                            </button>
                                        </form>
                                    </div>
                                @endif
                            </div>

                            <p class="mt-1">
                                {{ $chirp.message }}
                            </p>
                        </div>
                    </div>
                </div>
            </div>
        @empty
            <div class="hero py-12">
                <div class="hero-content text-center">
                    <div>
                        <svg class="mx-auto h-12 w-12 opacity-30" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8 12h.01M12 12h.01M16 12h.01M21 12c0 4.418-4.03 8-9 8a9.863 9.863 0 01-4.255-.949L3 20l1.395-3.72C3.512 15.042 3 13.574 3 12c0-4.418 4.03-8 9-8s9 3.582 9 8z"></path>
                        </svg>
                        <p class="mt-4 text-base-content/60">No chirps yet. Be the first to chirp!</p>
                    </div>
                </div>
            </div>
        @endforelse
    </div>
</div>
